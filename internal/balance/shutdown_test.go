package balance

import (
	"context"
	"testing"
	"time"

	"digitalbalance/internal/seal"
)

func TestShutdownLock(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.onScreen(parent)
	if err := r.Share(parent, true); err != nil {
		t.Fatal(err)
	}
	if err := r.Save(context.Background(), parent, "", 5, ActionDim); err != nil {
		t.Fatal(err)
	}
	if r.ShutdownLock() {
		t.Fatal("varsayılan kapalı olmalı")
	}
	r.run(7 * time.Minute)
	if r.shade == nil || r.shade.Power != "" {
		t.Fatalf("ayar kapalıyken sorulmamalı: %+v", r.shade)
	}
	if err := r.SetShutdownLock(true); err != nil {
		t.Fatal(err)
	}
	r.run(tickEvery)
	if r.shade.Power != PasswordWindows || r.shade.Account != `PC\anne` {
		t.Fatalf("Windows parolası sorulmalı: %+v", r.shade)
	}
	r.set("gizli")
	r.run(tickEvery)
	if r.shade.Power != PasswordParent {
		t.Fatalf("ebeveyn parolası sorulmalı: %+v", r.shade)
	}

	// Yanlış deneme ekranı açma denemeleriyle aynı sayaçtadır.
	r.input(ShadeInput{Password: "yanlış", Action: PowerShutdown}, PadWrong)
	if got := r.input(ShadeInput{Password: "yanlış"}, PadWrong); got.Left != 3 {
		t.Fatalf("sayaç ortak değil: %+v", got)
	}
	r.input(ShadeInput{Password: "gizli", Action: "format"}, PadError)
	for _, action := range []string{PowerShutdown, PowerSwitch} {
		if got := r.input(ShadeInput{Password: "gizli", Action: action}, PadAllow); got.Action != action {
			t.Fatalf("%+v", got)
		}
	}
	// Doğru parola ekranı açmaz ve süre vermez.
	r.input(ShadeInput{Choice: ChoiceHour}, "")
	r.run(tickEvery)
	if r.shade == nil || r.kinds(EventPower) != 2 || r.kinds(EventUnlock) != 0 {
		t.Fatalf("ekran açıldı: %+v", r.shade)
	}

	r.open() // servis yeniden başladı
	if !r.ShutdownLock() {
		t.Fatal("ayar kaydedilmedi")
	}
}

// Parolayla açılmayan ekranda parola yalnız kapatmaya yarar.
func TestShutdownLockKeepsScreenClosed(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	if err := r.Save(context.Background(), kid, "", 5, ActionDim); err != nil {
		t.Fatal(err)
	}
	if err := r.SetShutdownLock(true); err != nil {
		t.Fatal(err)
	}
	r.run(7 * time.Minute)
	if r.shade == nil || r.shade.Password != "" || r.shade.Power != PasswordWindows {
		t.Fatalf("%+v", r.shade)
	}
	r.input(ShadeInput{Password: winPassword}, "")
	r.input(ShadeInput{Choice: ChoiceFree}, "")
	r.input(ShadeInput{Password: winPassword, Action: PowerShutdown}, PadAllow)
	r.run(tickEvery)
	if r.shade == nil {
		t.Fatal("ekran açıldı")
	}
}

// Kapatma yolları ekran karartılmışken kapalıdır; parola, kilit ve durdurma geri açar (ADR-0016).
func TestSeal(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	var now *seal.State
	r.o.Seal = func(s *seal.State) error { now = s; return nil }
	check := func(step string, want *seal.State) {
		t.Helper()
		if (now == nil) != (want == nil) || now != nil && *now != *want {
			t.Fatalf("%s: %+v, beklenen %+v", step, now, want)
		}
	}
	full, locked := &seal.State{SID: kid}, &seal.State{SID: kid, Locked: true}
	id := r.limit(5, ActionDim)
	r.run(7 * time.Minute)
	check("ayar kapalı", nil)
	if err := r.SetShutdownLock(true); err != nil {
		t.Fatal(err)
	}
	r.run(tickEvery)
	check("karardı", full)
	r.input(ShadeInput{Password: "yanlış", Action: PowerSwitch}, PadWrong)
	check("yanlış parola", full)
	r.input(ShadeInput{Password: winPassword, Action: PowerSwitch}, PadAllow)
	check("izin", nil)
	r.run(powerTime / 2)
	check("izin sürüyor", nil)
	r.run(powerTime)
	check("kapatmaktan vazgeçildi", full)

	r.setLocked(1, true)
	r.run(tickEvery)
	check("kilitli", locked)
	r.run(time.Minute)
	check("kilitli kaldı", locked)
	if err := r.Skip(kid, id, true); err != nil {
		t.Fatal(err)
	}
	r.run(tickEvery)
	check("telefondan açıldı", nil)
	r.setLocked(1, false)
	if err := r.Skip(kid, id, false); err != nil {
		t.Fatal(err)
	}
	r.run(2 * time.Minute)
	check("yeniden karardı", full)

	r.set("gizli")
	r.run(tickEvery)
	r.input(ShadeInput{Password: "gizli"}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceParent}, PadDone)
	r.run(tickEvery)
	check("ebeveyn kullanıyor", nil)
	r.setLocked(1, true)
	r.run(tickEvery)
	r.setLocked(1, false)
	r.run(2 * time.Minute)
	check("ebeveyn bıraktı", full)

	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	r.Run(ctx)
	check("hizmet durdu", nil)
}

// Yalnız bir uygulama karartılmışken bilgisayar zaten kullanılabiliyordur.
func TestShutdownLockSkipsApps(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.shutdownLock = true
	for _, v := range []Shade{{}, {Hours: true}, {Break: true}, {Paused: true}} {
		if r.powerPad(&v) != PasswordWindows {
			t.Errorf("sorulmadı: %+v", v)
		}
	}
	if got := r.powerPad(&Shade{App: "Oyun"}); got != "" {
		t.Error(got)
	}
	r.SetHost(Host{})
	if got := r.powerPad(&Shade{}); got != "" {
		t.Error("doğrulanacak parola yokken soruldu")
	}
}
