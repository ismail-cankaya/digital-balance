//go:build windows

// Package win, motorun Windows'a dokunan bölümüdür: oturumlar, ekran karartma, yerel kanal, hizmet ve kurma.
package win

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"os"
	"path/filepath"
	"slices"
	"sync"
	"time"

	"digitalbalance/internal/api"
	"digitalbalance/internal/balance"
	"digitalbalance/internal/db"
	"digitalbalance/internal/lang"
	"digitalbalance/internal/power"
	"digitalbalance/internal/seal"
	"digitalbalance/internal/session"
	"digitalbalance/internal/shade"
)

var errNoHelper = errors.New("oturum yardımcısı bağlı değil")

// sealFile, geçici olarak değiştirilen Windows ayarlarının eski değerleridir (ADR-0016).
const sealFile = "sealed.json"

// Engine hizmetin çalıştırdığı motordur.
type Engine struct {
	Dir, Version string
	Log          *slog.Logger
	// SessionEvents, hizmetin oturum bildirimleridir.
	SessionEvents <-chan struct{}
}

// dirs, uzaktan kontrolün bildirdiği klasörlerdir.
type dirs struct {
	mu   sync.Mutex
	list []string
}

func (d *dirs) set(l []string) { d.mu.Lock(); d.list = slices.Clone(l); d.mu.Unlock() }
func (d *dirs) params() map[string]any {
	d.mu.Lock()
	defer d.mu.Unlock()
	return map[string]any{"programs": append([]string{}, d.list...)}
}

// Run ctx bitene kadar çalışır; dönerken ekranlar açıktır ve sayılan süre yazılmıştır.
func (r *Engine) Run(ctx context.Context) error {
	self, err := os.Executable()
	if err != nil {
		return err
	}
	d, err := db.Open(filepath.Join(r.Dir, "data.db"))
	if err != nil {
		return err
	}
	defer d.Close()
	// Hizmet karartma sürerken durduysa Windows'un eski ayarları sayaç beklenmeden döner.
	paths := seal.Open(filepath.Join(r.Dir, sealFile), seal.Windows{}, r.Log)
	restore := func() {
		if err := paths.Set(nil); err != nil {
			r.Log.Error("Windows'un eski ayarları geri konamadı", "err", err)
		}
	}
	restore()
	defer restore()
	helpers := session.NewManager(session.WindowsPlatform{}, self, r.Log, nil)
	screens := shade.New(shade.WindowsLaunch(self), r.Log)
	defer screens.Close()
	var own dirs
	var s *api.Service
	opt := options(d, helpers, screens, &own, func(key, password string) error { return s.Verify(key, password) }, r.Log)
	opt.Seal = paths.Set
	e, err := balance.Open(opt)
	if err != nil {
		return fmt.Errorf("süre sayacı açılamadı: %w", err)
	}
	s = api.New(api.Options{Engine: e, Version: r.Version, Log: r.Log, Programs: own.set, Stopped: screens.Close,
		Language: func(code string) {
			h := helpers.Helper()
			if h == nil {
				return // yeni yardımcı dili başlarken alır
			}
			go func() {
				c, cancel := context.WithTimeout(ctx, 5*time.Second)
				defer cancel()
				if _, err := h.Call(c, "language.set", map[string]string{"language": code}); err != nil {
					r.Log.Warn("yardımcının dili değiştirilemedi", "err", err)
				}
			}()
		}})
	var wg sync.WaitGroup
	defer wg.Wait() // kalan süre veritabanı kapanmadan yazılsın
	wg.Go(func() { helpers.Run(ctx) })
	wg.Go(func() { s.Run(ctx) })
	wg.Go(func() {
		for {
			select {
			case <-ctx.Done():
				return
			case <-r.SessionEvents:
				helpers.Notify()
			}
		}
	})
	ServePipe(ctx, EnginePipe(s.Serve, r.Log))
	return nil
}

// options sayacı bu bilgisayarın oturumlarına ve yardımcısına bağlar.
func options(d *db.DB, hs *session.Manager, sm *shade.Manager, own *dirs, verify func(key, password string) error, log *slog.Logger) balance.Options {
	call := func(ctx context.Context, session uint32, method string, params any) (json.RawMessage, error) {
		h := hs.Helper()
		if h == nil || h.SessionID() != session {
			return nil, errNoHelper
		}
		return h.Call(ctx, method, params)
	}
	sleep := power.NewController(power.WindowsOS{}, nil, nil)
	return balance.Options{
		DB: d, Log: log,
		Sessions: balance.Sessions, Accounts: balance.Accounts, Disconnect: balance.Disconnect,
		Zone: balance.Zone, Offset: balance.Offset, AsksPassword: balance.AsksPassword, Uptime: balance.Uptime, Awake: balance.Awake,
		Activity: func(ctx context.Context, session uint32) (balance.Activity, bool) {
			raw, err := call(ctx, session, "balance.activity", own.params())
			var r struct {
				Idle  int          `json:"idleSeconds"`
				Sound bool         `json:"sound"`
				App   *balance.App `json:"app"`
				Shade bool         `json:"shade"`
				Ask   int64        `json:"ask"`
			}
			if err != nil || json.Unmarshal(raw, &r) != nil {
				return balance.Activity{}, false
			}
			return balance.Activity{Idle: time.Duration(r.Idle) * time.Second, Sound: r.Sound, App: r.App, Shade: r.Shade, Ask: r.Ask}, true
		},
		Resolve: func(ctx context.Context, id string) (a balance.App, err error) {
			h := hs.Helper()
			if h == nil {
				return a, errNoHelper
			}
			raw, err := h.Call(ctx, "balance.resolve", map[string]any{"id": id})
			if err == nil {
				err = json.Unmarshal(raw, &a)
			}
			return a, err
		},
		Installed: func(ctx context.Context) ([]balance.App, error) {
			h := hs.Helper()
			if h == nil {
				return nil, errNoHelper
			}
			raw, err := h.Call(ctx, "balance.installed", nil)
			var r struct {
				Apps []balance.App `json:"apps"`
			}
			if err == nil {
				err = json.Unmarshal(raw, &r)
			}
			return r.Apps, err
		},
		Notify: func(ctx context.Context, session uint32, n balance.Notice) error {
			_, err := call(ctx, session, "balance.notice", map[string]any{"kind": n.Kind, "action": n.Action, "app": n.App, "ask": n.Ask, "hours": n.Hours,
				"leftSeconds": int(n.Left / time.Second), "inSeconds": int(n.In / time.Second)})
			return err
		},
		Front: func(ctx context.Context, session uint32) (*balance.App, bool, bool) {
			raw, err := sm.Call(ctx, session, "shade.front", own.params())
			var r struct {
				App   *balance.App `json:"app"`
				Shade bool         `json:"shade"`
			}
			if err != nil || json.Unmarshal(raw, &r) != nil {
				return nil, false, false
			}
			return r.App, r.Shade, true
		},
		Shade: func(ctx context.Context, session uint32, v *balance.Shade) (bool, error) {
			if v == nil {
				return false, sm.Hide(ctx, session)
			}
			shown := *v
			shown.Lang = lang.Code()
			raw, err := sm.Call(ctx, session, "shade.show", shown)
			var r struct {
				Asked bool `json:"asked"`
			}
			if err == nil {
				err = json.Unmarshal(raw, &r)
			}
			return r.Asked, err
		},
		ShadeWait: func(ctx context.Context, session uint32, reply balance.ShadeReply) (in balance.ShadeInput, err error) {
			raw, err := sm.Wait(ctx, session, reply)
			if err == nil {
				err = json.Unmarshal(raw, &in)
			}
			return in, err
		},
		ShadeLost: sm.Lost,
		Verify:    verify,
		Sleep:     func() error { return sleep.Suspend(false) },
		Lock: func(ctx context.Context, session uint32) error {
			_, err := call(ctx, session, "session.lock", nil)
			return err
		},
	}
}
