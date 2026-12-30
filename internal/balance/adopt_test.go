package balance

import (
	"context"
	"errors"
	"testing"
	"time"
)

// Sınırı olan hesap kişiye çevrilince hiçbir şey kaybolmaz.
func TestAdopt(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	must := func(err error) {
		t.Helper()
		if err != nil {
			t.Fatal(err)
		}
	}
	r.front(App{Keys: []string{"chess.exe"}, Name: "Satranç"})
	must(r.SaveLimit(context.Background(), kid, "", 60, ActionLock, LimitDays{}))
	r.run(2 * time.Minute)
	r.saveApp("chess.exe", 30, ActionWarn)
	must(r.SaveHours(kid, []Window{{Days: 127, From: 0, To: 1439}}, ActionSleep))
	must(r.SaveTask(kid, Task{Name: "Kitap oku", Minutes: 20, Daily: true}))
	must(r.SetBreaks(kid, Breaks{Every: 45, Length: 5}))
	limit := r.of(kid).Rules[0].ID
	must(r.Give(kid, limit, 15))
	r.run(3*time.Minute + tickEvery) // son dakika yalnız bellekte
	must(r.SetExempt(context.Background(), kid, "chess.exe", true))
	before := r.of(kid)
	if before.Used < 5*time.Minute || len(before.Rules) != 2 || before.Hours == nil {
		t.Fatalf("hazırlık %+v", before)
	}

	must(r.Adopt(kid, "", "Ali", "8-12"))
	check := func(when string) {
		t.Helper()
		sid := r.of(kid).Profile
		got, own := r.of(sid), r.of(kid)
		if got.Name != "Ali" || got.Age != "8-12" || !got.Kid {
			t.Fatalf("%s kişi %+v", when, got)
		}
		if got.Used != before.Used || got.Day != before.Day || got.Zone != before.Zone {
			t.Errorf("%s süre %v %s %q, önce %v %s %q", when, got.Used, got.Day, got.Zone, before.Used, before.Day, before.Zone)
		}
		if len(got.Rules) != 2 || got.Rules[0].ID != limit || got.Rules[0].Minutes != 60 || got.Rules[0].Action != ActionDim || got.Rules[0].Extra != 15*time.Minute || got.Rules[1].Action != ActionWarn {
			t.Errorf("%s sınırlar %+v", when, got.Rules)
		}
		if got.Hours == nil || got.Hours.Action != ActionDim || len(got.Tasks) != 1 || got.Breaks.Every != 45 || len(got.Exempt) != 1 {
			t.Errorf("%s öteki kurallar %+v", when, got)
		}
		if len(own.Rules) != 0 && !own.Current || len(own.Exempt) != 0 || len(own.Tasks) != 0 {
			t.Errorf("%s hesapta kaldı %+v", when, own)
		}
	}
	check("taşınınca")
	r.open()
	withPasswords(t, r)
	check("yeniden açılınca")
	sid := r.of(kid).Profile
	r.front(App{Keys: []string{"defter.exe"}, Name: "Defter"})
	r.run(2 * time.Minute)
	if got := r.of(sid).Used; got <= before.Used {
		t.Errorf("süre kişide sürmüyor: %v", got)
	}
	w, err := r.Week(sid, 0)
	if err != nil || w.Apps == nil {
		t.Errorf("kullanım kaydı %+v %v", w, err)
	}
	if err := r.Adopt(kid, sid, "", ""); !errors.Is(err, ErrUnknown) {
		t.Errorf("bağlı hesap yeniden taşındı: %v", err)
	}
	// Kişi silinince hesabında sınır kalmaz.
	must(r.RemoveKid(sid))
	r.run(tickEvery)
	if st := r.of(kid); st.Limited || st.Profile != "" || r.shade != nil {
		t.Errorf("silinince %+v", st)
	}
}

// Kişinin kendi sınırı varsa o kalır; iki sürenin toplamı sayılır.
func TestAdoptIntoPerson(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	sid := addKid(t, r, "Ayşe", 90)
	if err := r.Save(context.Background(), kid, "", 30, ActionLock); err != nil {
		t.Fatal(err)
	}
	r.run(4 * time.Minute)
	used := r.of(kid).Used
	if err := r.Adopt(kid, sid, "", ""); err != nil {
		t.Fatal(err)
	}
	if got := r.of(sid); len(got.Rules) != 1 || got.Rules[0].Minutes != 90 || got.Used != used || got.Age != "5-7" || got.Name != "Ayşe" {
		t.Errorf("%+v", got)
	}
	// İkinci hesabı da eklenince süreler toplanır.
	r.onScreen(parent)
	if err := r.Share(parent, true); err != nil {
		t.Fatal(err)
	}
	r.run(3 * time.Minute)
	more := r.of(parent).Used
	if more == 0 {
		t.Fatal("ikinci hesabın süresi yok")
	}
	if err := r.Adopt(parent, sid, "", ""); err != nil {
		t.Fatal(err)
	}
	if got := r.of(sid).Used; got != used+more {
		t.Errorf("toplam %v, beklenen %v", got, used+more)
	}
}

func TestAdoptRefusals(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	ali := addKid(t, r, "Ali", 60)
	if err := r.Save(context.Background(), kid, "", 30, ActionDim); err != nil {
		t.Fatal(err)
	}
	r.run(2 * time.Minute)
	saved := r.saved()
	for name, c := range map[string]struct {
		sid, kid, name, age string
		want                error
	}{
		"boş ad":         {kid, "", " ", "", ErrInvalid},
		"yaş":            {kid, "", "Can", "3", ErrInvalid},
		"aynı ad":        {kid, "", "ali", "", ErrName},
		"kişi yok":       {kid, "child:9", "", "", ErrUnknown},
		"hesap yok":      {"S-1-5-21-1-9", ali, "", "", ErrUnknown},
		"kişi kişiye":    {ali, ali, "", "", ErrUnknown},
		"tek yönetici":   {parent, ali, "", "", ErrNoOtherAdmin},
		"hesap hesaba":   {kid, parent, "", "", ErrUnknown},
		"tek, yeni kişi": {parent, "", "Can", "", ErrNoOtherAdmin},
	} {
		if err := r.Adopt(c.sid, c.kid, c.name, c.age); !errors.Is(err, c.want) {
			t.Errorf("%s: %v", name, err)
		}
	}
	// Yazılamazsa hiçbir şey değişmez.
	if _, err := r.db.Exec(`CREATE TRIGGER bozuk BEFORE UPDATE OF profile ON balance_accounts BEGIN SELECT RAISE(ABORT, 'disk'); END`); err != nil {
		t.Fatal(err)
	}
	if err := r.Adopt(kid, "", "Can", ""); err == nil {
		t.Fatal("hata bekleniyordu")
	}
	if _, err := r.db.Exec(`DROP TRIGGER bozuk`); err != nil {
		t.Fatal(err)
	}
	r.open()
	withPasswords(t, r)
	if got := r.saved(); got != saved || r.accounts["child:2"] != nil {
		t.Errorf("yarım kaldı\n%s\n%s", got, saved)
	}
}
