package balance

import (
	"context"
	"errors"
	"testing"
	"time"

	"digitalbalance/internal/authz"
)

const winPassword = "windows-parolasi"

// fakeHost, köprünün öteki ucundaki programdır: parolaları o bilir, denemeleri o sayar.
type fakeHost struct {
	parent string
	fails  map[string]int
}

// withPasswords motoru sahte programa bağlar; ekranı PC\anne'nin Windows parolası açar.
func withPasswords(t *testing.T, r *rig) {
	t.Helper()
	if r.host == nil {
		r.host = &fakeHost{fails: map[string]int{}}
	}
	h := r.host
	r.o.Verify = func(key, password string) error {
		want := h.parent
		if want == "" {
			want = winPassword
		}
		if h.fails[key] >= authz.MaxPasswordAttempts {
			return &authz.LockedOutError{RetryAfter: authz.LockoutDuration}
		}
		if password != want {
			h.fails[key]++
			return &authz.BadPasswordError{Remaining: authz.MaxPasswordAttempts - h.fails[key]}
		}
		h.fails[key] = 0
		return nil
	}
	r.SetHost(Host{ParentSet: h.parent != "", Opener: `PC\anne`})
}

// set ebeveyn parolasını koyar.
func (r *rig) set(password string) {
	r.host.parent = password
	r.SetHost(Host{ParentSet: true, Opener: `PC\anne`, Revision: 1})
}

// onScreen ekranı kullanan hesabı değiştirir.
func (r *rig) onScreen(sid string) {
	r.sessions = []Session{{ID: 1, SID: sid, Name: `PC\anne`}}
	r.tick(context.Background())
}

func (r *rig) input(in ShadeInput, want string) ShadeReply {
	r.t.Helper()
	got := r.padInput(1, in)
	if got.State != want {
		r.t.Fatalf("%+v → %+v, beklenen %q", in, got, want)
	}
	return got
}

func (r *rig) kinds(kind string) (n int) {
	r.eventMu.Lock()
	defer r.eventMu.Unlock()
	for _, x := range r.events {
		if x.Kind == kind {
			n++
		}
	}
	return n
}

func TestSharedAccountLimit(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.onScreen(parent)
	save := func(action string) error { return r.Save(context.Background(), parent, "", 5, action) }
	if err := save(ActionDim); !errors.Is(err, ErrNoOtherAdmin) {
		t.Fatalf("tek yönetici: %v", err)
	}
	if err := r.Share(parent, true); err != nil {
		t.Fatal(err)
	}
	if err := save(ActionLock); !errors.Is(err, ErrSharedAction) {
		t.Fatalf("kilit: %v", err)
	}
	if err := save(ActionDim); err != nil {
		t.Fatal(err)
	}
	if err := r.Share(parent, false); !errors.Is(err, ErrNoOtherAdmin) {
		t.Fatalf("sınır varken ortaklık kalktı: %v", err)
	}
	r.run(7 * time.Minute)
	if r.shade == nil || r.shade.Password != PasswordWindows || r.shade.Account != `PC\anne` {
		t.Fatalf("karartma: %+v", r.shade)
	}
	r.open() // servis yeniden başladı
	if st := r.of(parent); !st.Shared {
		t.Fatalf("kayıt: %+v", st)
	}
}

func TestUnlockChoices(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.onScreen(parent)
	if err := r.Share(parent, true); err != nil {
		t.Fatal(err)
	}
	if err := r.Save(context.Background(), parent, "", 5, ActionDim); err != nil {
		t.Fatal(err)
	}
	dark := func(want bool) {
		t.Helper()
		r.run(tickEvery)
		if (r.shade != nil) != want {
			t.Fatalf("karartma %+v, beklenen %v", r.shade, want)
		}
	}
	r.run(7 * time.Minute)
	dark(true)

	r.input(ShadeInput{Choice: ChoiceHalfHour}, "") // parolasız seçim geçmez
	dark(true)
	if got := r.input(ShadeInput{Password: "x"}, PadWrong); got.Left != authz.MaxPasswordAttempts-1 {
		t.Fatalf("kalan: %+v", got)
	}
	r.input(ShadeInput{Password: winPassword}, PadChoose)
	r.input(ShadeInput{}, PadKeep)
	r.run(chooseTime)
	r.input(ShadeInput{}, "") // seçim süresi geçti
	r.input(ShadeInput{Choice: ChoiceFree}, "")

	r.input(ShadeInput{Password: winPassword}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceHalfHour}, PadDone)
	dark(false)
	r.run(29 * time.Minute)
	dark(false)
	r.run(3 * time.Minute)
	dark(true)

	r.input(ShadeInput{Password: winPassword}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceParent}, PadDone)
	dark(false)
	used := r.of(parent).Used
	r.run(2 * time.Hour)
	r.used(parent, used)
	if st := r.of(parent); st.Now.Reason != NowParent {
		t.Fatalf("şu an: %+v", st.Now)
	}
	r.act.Idle = time.Hour // yerinden kalktı
	r.run(parentIdle - time.Minute)
	dark(false)
	r.act.Idle = 0
	r.run(time.Minute)
	r.setLocked(1, true)
	r.run(tickEvery)
	r.setLocked(1, false)
	r.run(2 * time.Minute)
	dark(true)

	r.input(ShadeInput{Password: winPassword}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceFree}, PadDone)
	r.run(5 * time.Hour)
	dark(false)
	if n := r.kinds(EventUnlock); n != 3 {
		t.Fatalf("açma olayı %d", n)
	}
}

func TestParentUseEndsWhenIdle(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.set("ebeveyn")
	r.limit(5, ActionDim)
	r.run(7 * time.Minute)
	r.input(ShadeInput{Password: "ebeveyn"}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceParent}, PadDone)
	r.helper = false // yardımcı kapatıldı: dokunma bilinmiyor
	r.run(parentIdle - time.Minute)
	if r.shade != nil {
		t.Fatal("erken karardı")
	}
	r.run(3 * time.Minute)
	if r.shade == nil {
		t.Fatal("yardımcıyı kapatmak süreyi serbest bıraktı")
	}
}

func TestScreenLockout(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.set("ebeveyn")
	r.limit(5, ActionDim)
	r.run(7 * time.Minute)
	if r.shade == nil || r.shade.Password != PasswordParent {
		t.Fatalf("karartma: %+v", r.shade)
	}
	r.input(ShadeInput{Password: winPassword}, PadWrong) // ebeveyn parolası varken yalnız o açar
	for range authz.MaxPasswordAttempts - 2 {
		r.input(ShadeInput{Password: "x"}, PadWrong)
	}
	r.input(ShadeInput{Password: "x"}, PadWait)
	if got := r.input(ShadeInput{Password: "ebeveyn"}, PadWait); got.Seconds <= 0 || got.Seconds > 300 {
		t.Fatalf("bekleme: %+v", got)
	}
	if r.kinds(EventBadPassword) != authz.MaxPasswordAttempts {
		t.Fatalf("yanlış parola olayı: %+v", r.events)
	}
}

func TestUnlockCoversWholeComputerRules(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.set("ebeveyn")
	game := App{Keys: []string{"start:oyun"}, Name: "Oyun"}
	r.act.App = &game
	r.run(time.Minute)
	if err := r.Save(context.Background(), kid, game.Keys[0], 4, ActionDim); err != nil {
		t.Fatal(err)
	}
	r.limit(20, ActionDim)
	r.run(6 * time.Minute)
	if r.shade == nil || r.shade.App != "Oyun" {
		t.Fatalf("karartma: %+v", r.shade)
	}
	r.input(ShadeInput{Password: "ebeveyn"}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceHour}, PadDone)
	r.run(tickEvery)
	if st := r.of(kid); r.shade != nil || st.Rules[0].Extra != 0 { // bilgisayarın tamamı değişmez
		t.Fatalf("uygulama açılınca: %+v %+v", r.shade, st.Rules)
	}
	r.run(16 * time.Minute)
	if r.shade == nil || r.shade.App != "" {
		t.Fatalf("bilgisayarın süresi: %+v", r.shade)
	}
	r.input(ShadeInput{Password: "ebeveyn"}, PadChoose)
	r.input(ShadeInput{Choice: ChoiceHour}, PadDone)
	r.run(50 * time.Minute)
	if r.shade != nil && r.shade.App == "" {
		t.Fatalf("bir saat dolmadan karardı: %+v", r.shade)
	}
}

func TestSharingTurnsLocksIntoDim(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.limit(30, ActionLock)
	if err := r.Share(kid, true); err != nil {
		t.Fatal(err)
	}
	r.open()
	if st := r.of(kid); !st.Shared || st.Rules[0].Action != ActionDim {
		t.Fatalf("%+v", st)
	}
}

func TestPadLoop(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.set("ebeveyn")
	r.limit(5, ActionDim)
	type step struct {
		reply ShadeReply
		in    ShadeInput
	}
	in, out := make(chan ShadeInput), make(chan ShadeReply, 8)
	r.o.ShadeWait = func(ctx context.Context, _ uint32, reply ShadeReply) (ShadeInput, error) {
		out <- reply
		select {
		case x := <-in:
			return x, nil
		case <-ctx.Done():
			return ShadeInput{}, ctx.Err()
		}
	}
	lost := false
	r.o.ShadeLost = func(uint32) bool { return lost }
	r.run(6*time.Minute + 10*tickEvery)
	for _, x := range []step{{ShadeReply{}, ShadeInput{Password: "x"}}, {ShadeReply{State: PadWrong, Left: 4}, ShadeInput{Password: "ebeveyn"}},
		{ShadeReply{State: PadChoose}, ShadeInput{Choice: ChoiceHour}}} {
		if got := <-out; got != x.reply {
			t.Fatalf("yanıt %+v, beklenen %+v", got, x.reply)
		}
		in <- x.in
	}
	for end := time.Now().Add(5 * time.Second); r.kinds(EventUnlock) == 0 && time.Now().Before(end); time.Sleep(time.Millisecond) {
	}
	lost = true
	r.run(10 * tickEvery)
	if r.shade != nil || r.kinds(EventShadeClosed) != 0 {
		t.Fatalf("açılmadı: %+v", r.events)
	}
	if len(out) != 0 {
		t.Fatal("karartma kalkınca bekleyen kalmamalı")
	}
	r.run(62 * time.Minute)
	if r.kinds(EventShadeClosed) != 1 {
		t.Fatalf("kapatma bir kez bildirilmeli: %d", r.kinds(EventShadeClosed))
	}
}

// Parola değişince, eskisiyle açılmış seçim ekranı kapanır; program bağlı değilken ekran açılmaz.
func TestPasswordChangeClosesChoice(t *testing.T) {
	r := newRig(t)
	withPasswords(t, r)
	r.set("ebeveyn")
	r.limit(5, ActionDim)
	r.run(7 * time.Minute)
	r.input(ShadeInput{Password: "ebeveyn"}, PadChoose)
	r.host.parent = "yenisi"
	r.SetHost(Host{ParentSet: true, Opener: `PC\anne`, Revision: 2})
	r.input(ShadeInput{Choice: ChoiceFree}, "")
	r.o.Verify = func(string, string) error { return authz.ErrUnavailable }
	r.input(ShadeInput{Password: "yenisi"}, PadError)
	if r.kinds(EventBadPassword) != 0 {
		t.Fatal("doğrulanamayan parola yanlış sayıldı")
	}
}
