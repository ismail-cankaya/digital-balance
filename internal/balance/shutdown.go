package balance

import (
	"database/sql"
	"errors"
)

// Kapatma şifresi (ADR-0015): bilgisayarın tamamı karartılmışken ekrandaki kapatma ve hesap değiştirme
// düğmeleri parola ister. Parola yalnız o işi yapar, ekranı açmaz.

// Karartma ekranında parolayla yapılabilen işler (ShadeInput.Action).
const (
	PowerShutdown = "shutdown"
	PowerSwitch   = "switch"
)

const optionShutdownLock = "shutdownLock"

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
