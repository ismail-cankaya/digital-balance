package balance

import (
	"context"
	"errors"
	"testing"
	"time"
)

// on tarayıcıda açık site.
func on(site string) App { a := browser; a.Site = site; return a }

func TestSiteApp(t *testing.T) {
	for id, want := range map[string]bool{"site:poki.com": true, "site:oyun.example.com.tr": true, "site:": false, "site:poki": false,
		"site:Poki.com": false, "site:poki.com/tr": false, "site:a b.com": false, "steam:1": false} {
		if _, ok := siteApp(id); ok != want {
			t.Errorf("%q %v", id, ok)
		}
	}
	for s := range knownSites {
		if _, ok := siteApp(siteKey + s); !ok {
			t.Errorf("listedeki %q site değil", s)
		}
	}
}

func TestSitesCounted(t *testing.T) {
	r := newRig(t)
	r.listed = map[string]App{"start:Chrome": browser}
	r.saveApp("start:Chrome", 60, ActionLock)
	r.saveApp("cat:game", 30, ActionLock)
	for _, s := range []string{"m.youtube.com", "poki.com", "ozel.example.com", ""} {
		r.front(on(s))
		r.run(5 * time.Minute)
	}
	// Bilinmeyen sitenin adı yazılmaz; süreler tarayıcıyla birlikte bir kez sayılır.
	r.used(kid, 20*time.Minute)
	want := map[string]time.Duration{"youtube.com": 5 * time.Minute, "poki.com": 5 * time.Minute, "Chrome": 10 * time.Minute}
	r.appUse(want)
	check := func() {
		t.Helper()
		for _, x := range r.of(kid).Rules {
			w := 20 * time.Minute // tarayıcının sınırı siteleri de kapsar
			if x.Category() == CategoryGame {
				w = 5 * time.Minute
			}
			if d := (x.Used - w).Abs(); d > 2*tickEvery {
				t.Errorf("%s: %v, beklenen %v", x.App.Name, x.Used, w)
			}
		}
	}
	check()
	r.mu.Lock()
	r.flushAll()
	r.mu.Unlock()
	r.open()
	r.appUse(want)
	check()
	w, err := r.Week(kid, 0)
	if err != nil {
		t.Fatal(err)
	}
	if len(w.Apps) != 3 || w.Categories[CategoryVideo] < 4*time.Minute {
		t.Errorf("hafta %+v %v", w.Apps, w.Categories)
	}
}

func TestSiteLimit(t *testing.T) {
	r := newRig(t)
	r.saveApp("site:example.com", 5, ActionDim)
	r.front(on("oyun.example.com")) // alt adı da kapsar
	r.run(8 * time.Minute)
	v := r.shade
	if v == nil || !v.Site || v.App != "example.com" {
		t.Fatalf("karartma %+v", v)
	}
	if v := r.see(on("example.org")); v != nil {
		t.Errorf("başka sitede karanlık %+v", v)
	}
	if v := r.see(on("")); v != nil {
		t.Errorf("boş sekmede karanlık %+v", v)
	}
	if err := r.Save(context.Background(), kid, "site:olmaz", 5, ActionDim); !errors.Is(err, ErrNoApp) {
		t.Errorf("geçersiz site: %v", err)
	}
}

func TestSiteGate(t *testing.T) {
	r := newRig(t)
	ctx := context.Background()
	r.gateApp("site:poki.com", AppBlocked)
	if v := r.see(on("poki.com")); v == nil || !v.Blocked || !v.Site || v.App != "poki.com" || v.Ask != "closed" {
		t.Errorf("engelli site %+v", v)
	}
	if v := r.see(on("youtube.com")); v != nil {
		t.Errorf("öteki site kapalı %+v", v)
	}
	// Yeni uygulama onayında siteler ayrıca sorulmaz; tarayıcı yeniyse tarayıcı sorulur.
	r.gateApp("site:poki.com", "")
	r.listed = map[string]App{"start:Chrome": browser}
	if err := r.SetGate(ctx, kid, GateApprove); err != nil {
		t.Fatal(err)
	}
	if v := r.see(on("youtube.com")); v != nil {
		t.Errorf("bilinen tarayıcının sitesi kapalı %+v", v)
	}
	other := App{Keys: []string{"file:yeni|tarayici"}, Name: "Yeni", Site: "youtube.com"}
	if v := r.see(other); v == nil || v.Site || v.App != "Yeni" {
		t.Errorf("yeni tarayıcı %+v", v)
	}
}

func TestSiteHomework(t *testing.T) {
	r := newRig(t)
	r.listed = map[string]App{"start:Chrome": browser}
	ctx := context.Background()
	var all Days
	for i := range 7 {
		all |= 1 << i
	}
	if err := r.SetHomework(kid, []Window{{Days: all, From: 0, To: 12 * 60}, {Days: all, From: 12 * 60, To: 0}}); err != nil {
		t.Fatal(err)
	}
	if v := r.see(on("eba.gov.tr")); v != nil {
		t.Errorf("ders sitesi kapalı %+v", v)
	}
	if v := r.see(on("youtube.com")); v == nil || v.Site || v.App != "Chrome" {
		t.Errorf("ders olmayan tarayıcı %+v", v)
	}
	if err := r.SetCategory(ctx, "start:Chrome", CategoryStudy); err != nil {
		t.Fatal(err)
	}
	if v := r.see(on("youtube.com")); v == nil || !v.Site || !v.Homework || v.App != "youtube.com" {
		t.Errorf("ders tarayıcısında video %+v", v)
	}
	r.helper, r.raw = false, func() (*App, bool) { a := copied; return &a, true } // yardımcı kapatıldı
	r.see(on("youtube.com"))
	if r.shade == nil || !r.shade.Site {
		t.Errorf("yardımcı kapanınca site unutuldu %+v", r.shade)
	}
	r.helper = true
	if v := r.see(on("ozel.example.com")); v != nil {
		t.Errorf("ders tarayıcısında bilinmeyen site kapalı %+v", v)
	}
	if err := r.SetCategory(ctx, "site:youtube.com", CategoryStudy); err != nil {
		t.Fatal(err)
	}
	if v := r.see(on("youtube.com")); v != nil {
		t.Errorf("ders seçilen site kapalı %+v", v)
	}
}
