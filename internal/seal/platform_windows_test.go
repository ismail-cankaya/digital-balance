//go:build windows

package seal

import (
	"errors"
	"testing"

	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/registry"
)

// Windows'un ayarlarına dokunmaz: okur, yazmayı kendi geçici anahtarında dener.
func TestWindows(t *testing.T) {
	p := Windows{}
	plan := p.Scheme()
	if plan == "" {
		t.Skip("güç planı okunamadı")
	}
	for _, n := range []string{ButtonAC, ButtonDC} {
		if v, ok, err := p.Read(Key{Power, plan, n}); err != nil || !ok || v > 4 {
			t.Errorf("düğme %s: %d %v %v", n, v, ok, err)
		}
	}
	if _, _, err := p.Read(Key{Machine, system, "shutdownwithoutlogon"}); err != nil {
		t.Error(err)
	}
	if _, _, err := p.Read(Key{"S-1-5-21-0-0-0-4242", system, "NoClose"}); !errors.Is(err, ErrNoHive) {
		t.Errorf("olmayan hesap: %v", err)
	}
	u, err := windows.GetCurrentProcessToken().GetTokenUser()
	if err != nil {
		t.Fatal(err)
	}
	k := Key{u.User.Sid.String(), `Software\DigitalBalanceTest`, "deger"}
	defer registry.DeleteKey(registry.CURRENT_USER, k.Path)
	if _, ok, err := p.Read(k); ok || err != nil {
		t.Fatal(ok, err)
	}
	if err := p.Write(k, 7); err != nil {
		t.Fatal(err)
	}
	if v, ok, err := p.Read(k); v != 7 || !ok || err != nil {
		t.Error(v, ok, err)
	}
	if err := errors.Join(p.Delete(k), p.Delete(k)); err != nil {
		t.Error(err)
	}
	if _, ok, _ := p.Read(k); ok {
		t.Error("silinmedi")
	}
}
