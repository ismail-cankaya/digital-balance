// Package helper, motorun kullanıcı oturumundaki yardımcısının ve ekranı karartan sürecinin
// işleridir; hizmetin boru isteklerini işler.
package helper

import (
	"context"
	"encoding/json"
	"errors"

	"digitalbalance/internal/ipc"
	"digitalbalance/internal/protocol"
)

var (
	// ErrAppUnknown: kimlik listede yok.
	ErrAppUnknown = errors.New("uygulama listede yok")
	// ErrAppsNotReady: ilk tarama henüz bitmedi.
	ErrAppsNotReady = errors.New("uygulama listesi hazır değil")
)

func invalid(msg string) *protocol.Error {
	return &protocol.Error{Code: protocol.CodeInvalidParams, Message: msg}
}

func unavailable(msg string) *protocol.Error {
	return &protocol.Error{Code: protocol.CodeUnavailable, Message: msg}
}

// Handler zincirin sonudur: ekranı kilitler, gerisini tanımaz.
func Handler(lock func() error) ipc.Handler {
	return func(_ context.Context, method string, _ json.RawMessage) (any, *protocol.Error) {
		if method != "session.lock" {
			return nil, &protocol.Error{Code: protocol.CodeUnknownMethod, Message: "Bilinmeyen metot: " + method}
		}
		if err := lock(); err != nil {
			return nil, unavailable("Bilgisayar kilitlenemedi")
		}
		return struct{}{}, nil
	}
}

// Run boruya bağlanır ve istekleri boru kapanana veya ctx bitene kadar işler.
func Run(ctx context.Context, pipe string, h ipc.Handler, checkServer func(ipc.ServerInfo) error) error {
	c, err := ipc.Dial(pipe, checkServer)
	if err != nil {
		return err
	}
	defer c.Close()
	return c.Serve(ctx, h)
}
