package balance

import (
	"database/sql"
	"errors"
	"slices"
	"time"

	"digitalbalance/internal/seal"
)

// Kapatma şifresi (ADR-0015): bilgisayarın tamamı karartılmışken ekrandaki kapatma ve hesap değiştirme
// düğmeleri parola ister. Parola yalnız o işi yapar, ekranı açmaz.

// Karartma ekranında parolayla yapılabilen işler (ShadeInput.Action).
const (
	PowerShutdown = "shutdown"
	PowerSwitch   = "switch"
)

const optionShutdownLock = "shutdownLock"

// powerTime: doğru paroladan sonra Windows'un kapatma yolları bu kadar açık kalır. Kaydedilmemiş iş
// yüzünden kapanmayan bilgisayarda sonra yeniden kapanır.
const powerTime = time.Minute

// ShutdownLock: kapatmadan önce parola sorulur.
func (e *Engine) ShutdownLock() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.shutdownLock
}

// SetShutdownLock ayarı değiştirir. Parolayı çağıran önceden doğrular.
func (e *Engine) SetShutdownLock(on bool) error {
	e.mu.Lock()
	err := e.s.saveOption(optionShutdownLock, on)
	if err == nil {
		e.shutdownLock = on
	}
	e.mu.Unlock()
	if err == nil {
		e.changed()
	}
	return err
}

// powerPad, karartılan ekranda kapatmak için sorulacak paroladır; boş: sorulmaz. Yalnız bir uygulama
// karartılmışsa bilgisayar zaten kullanılabiliyordur. e.mu altında çağrılır.
func (e *Engine) powerPad(v *Shade) string {
	switch {
	case !e.shutdownLock || v.App != "":
		return ""
	case e.host.ParentSet:
		return PasswordParent
	case e.host.Opener == "": // doğrulanacak hesap yok: kimse kapatamazdı
		return ""
	}
	return PasswordWindows
}

// sealing kapatılacak Windows yollarıdır; nil: hiçbiri. Oturum kilitlenince karartma kalkar ama süre
// dolu kaldıkça kapatma gizli kalır. e.mu altında çağrılır.
func (e *Engine) sealing(wall time.Time, awake time.Duration) *seal.State {
	for _, s := range e.sessions {
		l := e.live[s.ID]
		if l == nil || !l.sealed || awake < l.allowed {
			continue
		}
		if !l.locked {
			if l.sealed = l.dimmed; !l.sealed { // ekran açıldı, ör. ebeveyn kullanıyor
				continue
			}
			return &seal.State{SID: l.sid}
		}
		if l.sealed = e.shutdownLock && e.stillOver(e.who(l.sid), wall); l.sealed {
			return &seal.State{SID: l.sid, Locked: true}
		}
	}
	return nil
}

// stillOver: kilit açılsa ekran yine kararırdı.
func (e *Engine) stillOver(a *account, wall time.Time) bool {
	return a != nil && (a.paused || slices.ContainsFunc(a.rules, func(r Rule) bool {
		v := e.judge(a, r, wall)
		return r.whole() && r.Action == ActionDim && v.Over && !v.Skipped && !v.Off
	}))
}

// seal yolları want'a göre kapatır; want nil ise geri açar. want sırası gelince e.mu altında
// sorulur: o arada verilen izin ezilmesin.
func (e *Engine) seal(want func() *seal.State) {
	if e.o.Seal == nil {
		return
	}
	e.sealMu.Lock()
	defer e.sealMu.Unlock()
	var s *seal.State
	if want != nil {
		e.mu.Lock()
		s = want()
		e.mu.Unlock()
	}
	err := e.o.Seal(s)
	e.mu.Lock()
	defer e.mu.Unlock()
	now := ""
	if err != nil {
		now = err.Error()
	}
	if now != e.sealErr && err != nil {
		e.o.Log.Warn("Windows'un kapatma yolları değiştirilemedi", "err", err)
	}
	e.sealErr = now
}

func (s store) saveOption(name string, on bool) error {
	_, err := s.db.Exec(`INSERT INTO balance_options (name, value) VALUES (?, ?)
		ON CONFLICT (name) DO UPDATE SET value = excluded.value`, name, on)
	return err
}

func (s store) loadOption(name string) (on bool, err error) {
	err = s.db.QueryRow(`SELECT value FROM balance_options WHERE name = ?`, name).Scan(&on)
	if errors.Is(err, sql.ErrNoRows) {
		return false, nil
	}
	return on, err
}
