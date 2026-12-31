package balance

import (
	"context"
	"log/slog"
	"time"

	"digitalbalance/internal/db"
)

// OpenFake yalnız deneme motoru (cmd/digitalbalance-testengine) içindir: tek standart ve tek yönetici hesaplı bilgisayar;
// hiçbir şey kilitlenmez.
func OpenFake(d *db.DB, verify func(key, password string) error, log *slog.Logger) (*Engine, error) {
	start := time.Now()
	// Saat öğlenden başlar: sınamalar gece koşunca da kullanım saatleri açıktır, gün dönmez.
	noon := start.UTC().Truncate(24 * time.Hour).Add(12 * time.Hour)
	since := func() time.Duration { return time.Hour + time.Since(start) }
	return Open(Options{
		DB: d, Log: log,
		Sessions: func() ([]Session, error) { return []Session{{ID: 1, SID: "S-1-5-21-0-1001", Name: `TEST\cocuk`}}, nil },
		Activity: func(context.Context, uint32) (Activity, bool) {
			return Activity{App: &App{Keys: []string{"start:sahte"}, Name: "Sahte Uygulama"}}, true
		},
		Resolve: func(_ context.Context, id string) (App, error) {
			return App{Keys: []string{id}, Name: "Listedeki " + id}, nil
		},
		Installed:  func(context.Context) ([]App, error) { return []App{{Keys: []string{"start:eski"}, Name: "Eski"}}, nil },
		Notify:     func(context.Context, uint32, Notice) error { return nil },
		Lock:       func(context.Context, uint32) error { return nil },
		Shade:      func(context.Context, uint32, *Shade) (bool, error) { return false, nil },
		Sleep:      func() error { return nil },
		Disconnect: func(uint32) error { return nil },
		Accounts: func() ([]Account, error) {
			return []Account{{SID: "S-1-5-21-0-1001", Name: `TEST\cocuk`}, {SID: "S-1-5-21-0-1002", Name: `TEST\yonetici`, Admin: true}}, nil
		},
		Verify: verify,
		Zone:   func() string { return "UTC" },
		Offset: func(string, time.Time) (int, bool) { return 0, true },
		Now:    func() time.Time { return noon.Add(time.Since(start)) },
		Uptime: since, Awake: since, LockWait: time.Millisecond,
	})
}
