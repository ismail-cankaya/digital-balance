//go:build windows

package win

import (
	"context"
	"errors"
	"log/slog"

	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/svc"
)

// RunService motoru hizmet olarak çalıştırır.
func RunService(e *Engine) error {
	events := make(chan struct{}, 1)
	e.SessionEvents = events
	err := svc.Run(ServiceName, &handler{e, e.Log, events})
	if errors.Is(err, windows.ERROR_FAILED_SERVICE_CONTROLLER_CONNECT) {
		return errors.New("bu komutu Windows hizmet yöneticisi çalıştırır")
	}
	return err
}

type handler struct {
	e      *Engine
	log    *slog.Logger
	events chan struct{}
}

func (h *handler) Execute(_ []string, req <-chan svc.ChangeRequest, st chan<- svc.Status) (bool, uint32) {
	const accepts = svc.AcceptStop | svc.AcceptShutdown | svc.AcceptSessionChange
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	done := make(chan error, 1)
	go func() { done <- h.e.Run(ctx) }()
	st <- svc.Status{State: svc.Running, Accepts: accepts}
	for {
		select {
		case err := <-done:
			if err != nil {
				h.log.Error("motor durdu", "err", err)
				return true, 1 // hizmet yöneticisi yeniden başlatır
			}
			return false, 0
		case c := <-req:
			switch c.Cmd {
			case svc.Interrogate:
				st <- c.CurrentStatus
			case svc.SessionChange:
				select {
				case h.events <- struct{}{}:
				default:
				}
			case svc.Stop, svc.Shutdown:
				st <- svc.Status{State: svc.StopPending, WaitHint: uint32(stopWait.Milliseconds())}
				cancel()
			}
		}
	}
}
