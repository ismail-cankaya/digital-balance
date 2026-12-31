package balance

import (
	"context"
	"testing"
	"time"
)

func (r *rig) remains(sid string) time.Duration { return r.of(sid).Rules[0].Remaining }

func TestSharedTime(t *testing.T) {
	r := newRig(t)
	r.limit(60, ActionLock)
	r.run(10 * time.Minute)
	day := r.of(kid).Day
	away := func(used, extra time.Duration) []Here {
		return r.Sync([]Elsewhere{{SID: kid, Peer: "b", Name: "Salon", Day: day, Used: used, Extra: extra}})
	}
	h := away(20*time.Minute, 0)
	if len(h) != 1 || h[0].SID != kid || h[0].Day != day || (h[0].Used-10*time.Minute).Abs() > 2*tickEvery || h[0].Extra != 0 {
		t.Fatalf("buradaki süre: %+v", h)
	}
	if got := r.remains(kid); (got - 30*time.Minute).Abs() > 2*tickEvery {
		t.Fatalf("iki bilgisayarın süresi düşmeli: %v", got)
	}
	r.used(kid, 10*time.Minute) // buradaki süreye karışmaz
	if x := r.of(kid).Elsewhere; len(x) != 1 || x[0].Name != "Salon" {
		t.Fatalf("%+v", x)
	}
	away(50*time.Minute, 0)
	r.run(2 * time.Minute)
	if r.locks == 0 {
		t.Fatal("öbür bilgisayardaki süreyle dolan sınır kilitlemeli")
	}
	// Orada verilen ek süre burada da geçer.
	away(50*time.Minute, 30*time.Minute)
	if v := r.of(kid).Rules[0]; v.Over || v.Remaining < 25*time.Minute {
		t.Fatalf("ek süre geçmedi: %+v", v.Verdict)
	}
	// Burada verilen de öbür tarafa bildirilir; aşılan süre eklenenden düşmez.
	away(80*time.Minute, 0)
	if err := r.Give(kid, r.of(kid).Rules[0].ID, 15); err != nil {
		t.Fatal(err)
	}
	if got := r.remains(kid); got != 15*time.Minute {
		t.Fatalf("kalan %v", got)
	}
	if h := away(80*time.Minute, 0); h[0].Extra < 15*time.Minute {
		t.Fatalf("%+v", h)
	}
	// Bağ kalkınca yalnız buradaki süre kalır.
	r.Sync(nil)
	if r.of(kid).Elsewhere != nil || r.remains(kid) < 45*time.Minute {
		t.Fatal("öbür bilgisayarın süresi kaldı")
	}
}

func TestSharedTimeOtherDay(t *testing.T) {
	r := newRig(t)
	r.limit(60, ActionLock)
	r.Sync([]Elsewhere{{SID: kid, Peer: "b", Day: "2027-01-09", Used: time.Hour}})
	if r.of(kid).Rules[0].Over {
		t.Fatal("dünün süresi bugünden düşmemeli")
	}
	r.Sync([]Elsewhere{{SID: kid, Peer: "b", Day: r.of(kid).Day, Used: time.Hour}})
	if !r.of(kid).Rules[0].Over {
		t.Fatal("dolmalıydı")
	}
	r.wall, r.up, r.awake = r.wall.Add(24*time.Hour), r.up+24*time.Hour, r.awake+24*time.Hour
	r.tick(context.Background())
	if r.of(kid).Rules[0].Over {
		t.Fatal("yeni günde süre baştan başlamalı")
	}
	if len(r.Sync([]Elsewhere{{SID: "S-1-5-21-1-9999", Peer: "b"}})) != 0 {
		t.Fatal("bilinmeyen hesap atlanmalı")
	}
}

// Kişiye bağlanan hesapta süre kişinindir: bağ, hesabın kimliğiyle kurulmuş olsa da sürer.
func TestSharedTimeFollowsPerson(t *testing.T) {
	r := newRig(t)
	r.limit(60, ActionLock)
	if err := r.Adopt(kid, "", "Ali", ""); err != nil {
		t.Fatal(err)
	}
	day := r.of(kid).Day
	h := r.Sync([]Elsewhere{{SID: kid, Peer: "b", Day: day, Used: 40 * time.Minute}})
	person := r.of(kid).Profile
	if len(h) != 1 || h[0].SID != kid {
		t.Fatalf("%+v", h)
	}
	if got := r.remains(person); got > 20*time.Minute+2*tickEvery {
		t.Fatalf("kişinin süresinden düşmeli: %v", got)
	}
}
