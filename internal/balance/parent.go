package balance

import (
	"context"
	"errors"
	"slices"
	"time"

	"digitalbalance/internal/authz"
)

// Kararan ekranın parola kutusu ve ortak hesap. Süre dolunca ekran parola sorar: ebeveyn parolası
// konmuşsa onu, ortak hesapta konmamışsa Windows yönetici hesabınınkini. Parolayı motor bilmez;
// köprünün öteki ucu doğrular (Options.Verify).

const (
	// chooseTime: doğru paroladan sonra seçim yapmak için geçen süre.
	chooseTime = time.Minute
	// parentIdle: "Ben kullanıyorum" bu kadar dokunulmayınca biter.
	parentIdle = 30 * time.Minute
)

// Shade.Password: ekranda hangi parolanın sorulduğu.
const (
	PasswordParent  = "parent"  // ebeveyn parolası
	PasswordWindows = "windows" // Shade.Account hesabının Windows parolası
)

// Ekrandaki seçimler.
const (
	ChoiceHalfHour = "30"
	ChoiceHour     = "60"
	ChoiceFree     = "free"   // bugün serbest
	ChoiceParent   = "parent" // ben kullanıyorum
)

// Ekranın parolaya yanıtı.
const (
	PadChoose = "choose" // parola doğru, seçim bekleniyor
	PadDone   = "done"
	PadAllow  = "allow" // parola doğru, Action yapılabilir; ekran kapalı kalır
	PadWrong  = "wrong" // Left: kalan deneme
	PadWait   = "wait"  // Seconds: kilidin kalanı
	PadBlank  = "blank" // Windows hesabının parolası yok
	PadError  = "error"
	PadKeep   = "keep" // ekranda ne varsa kalsın
)

var (
	// ErrSharedAction: ortak hesapta ekran yalnız uyarır ya da kararır; kilit Windows parolasıyla,
	// yani çocuğun açamayacağı bir yerde değil, açılırdı.
	ErrSharedAction = errors.New("balance: ortak hesapta yalnız uyarı ve karartma")
)

// Host, köprünün öteki ucundaki programın durumudur; o bağlanınca ve değişince bildirir.
type Host struct {
	// ParentSet: ebeveyn parolası konmuş.
	ParentSet bool
	// Opener, ebeveyn parolası yokken ekranı açan Windows hesabının adıdır.
	Opener string
	// Revision parola her değiştiğinde değişir: eski parolayla açılmış seçim ekranı kapanır.
	Revision int64
}

// SetHost programın durumunu değiştirir.
func (e *Engine) SetHost(h Host) {
	e.mu.Lock()
	same := e.host == h
	if e.host.Revision != h.Revision {
		for _, l := range e.live {
			l.openUntil = 0
		}
	}
	e.host = h
	e.mu.Unlock()
	if !same {
		e.changed()
	}
}

// ShadeInput, kararan ekranda yapılandır; ikisi de boşsa bir şey yapılmadı.
type ShadeInput struct {
	Password string `json:"password"`
	Choice   string `json:"choice"`
	// Action doluysa parola ekranı açmaz, yalnız bu işe izin verir (PowerShutdown, PowerSwitch).
	Action string `json:"action"`
}

// ShadeReply, ekranda gösterilecek durumdur; State boşsa parola bekleniyor.
type ShadeReply struct {
	State   string `json:"state"`
	Action  string `json:"action"` // PadAllow
	Left    int    `json:"left"`
	Seconds int    `json:"seconds"`
}

// nameOf hesabın bugünkü adıdır; bilgisayarda yoksa son bilinen. e.mu altında çağrılır.
func (e *Engine) nameOf(sid string, list []Account) string {
	if sid == "" {
		return ""
	}
	if i := slices.IndexFunc(list, func(x Account) bool { return x.SID == sid }); i >= 0 {
		return list[i].Name
	}
	if a := e.accounts[sid]; a != nil {
		return a.name
	}
	return ""
}

func (e *Engine) canAdmin(sid string) bool {
	a := e.accounts[sid]
	return a == nil || !a.limited() && a.profile == "" || a.shared
}

// Shared: hesap ortak kullanılıyor.
func (e *Engine) Shared(sid string) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	a := e.accounts[sid]
	return a != nil && a.shared
}

// Share hesabın ortak kullanıldığını işaretler: sınır, kendi yöneticisine de konabilir ve süre
// dolunca ekran parolayla açılır. Ekranı açacak parolayı çağıran önceden doğrular.
func (e *Engine) Share(sid string, on bool) error {
	if on && e.Shared(sid) {
		return nil
	}
	list, err := e.o.Accounts()
	if err != nil {
		return err
	}
	e.mu.Lock()
	err = e.share(sid, on, list)
	e.mu.Unlock()
	if err == nil {
		e.changed()
	}
	return err
}

func (e *Engine) share(sid string, on bool, list []Account) error {
	a := e.accounts[sid]
	if a == nil {
		i := slices.IndexFunc(list, func(x Account) bool { return x.SID == sid })
		if i < 0 {
			return ErrUnknown
		}
		a = newAccount(sid, list[i].Name)
		e.roll(a, e.o.Now().Round(0))
	}
	if a.kid {
		return ErrUnknown
	}
	if !on && (a.limited() || a.profile != "") && !e.otherAdmin(sid, list) {
		return ErrNoOtherAdmin
	}
	if on {
		for i := range a.rules { // ortak hesapta kilit ve uyku yok
			if r := a.rules[i]; r.Action != ActionWarn && r.Action != ActionDim {
				r.Action = ActionDim
				if _, err := e.s.saveRule(a, r); err != nil {
					return err
				}
				a.rules[i] = r
			}
		}
	}
	if err := e.s.share(a, on); err != nil {
		return err
	}
	a.shared = on
	if !on {
		if a.child != ChildAlways { // yalnız seçilince bağlıydı
			a.profile = ""
		}
		a.child = ChildAlways
	}
	e.accounts[sid] = a
	return nil
}

// otherAdmin: sid sınırlanırsa Windows parolasıyla yetki verebilecek başka yönetici kalıyor.
func (e *Engine) otherAdmin(sid string, list []Account) bool {
	return slices.ContainsFunc(list, func(x Account) bool { return x.Admin && x.SID != sid && e.canAdmin(x.SID) })
}

// padFor, kararan ekranda sorulacak paroladır. e.mu altında çağrılır.
func (e *Engine) padFor(a *account, v *Shade) {
	switch {
	case e.host.ParentSet:
		v.Password = PasswordParent
	case a.shared:
		v.Password = PasswordWindows
	}
}

// pad kararan ekranın parola kutusunu yürütür; karartma kalkınca ya da süreç kapanınca biter.
// Her oturumda bir tane çalışır.
func (e *Engine) pad(ctx context.Context, session uint32) {
	e.mu.Lock()
	l := e.live[session]
	if l == nil || l.pad || e.o.ShadeWait == nil {
		e.mu.Unlock()
		return
	}
	l.pad = true
	e.mu.Unlock()
	go func() {
		defer func() {
			e.mu.Lock()
			l.pad = false
			e.mu.Unlock()
		}()
		var reply ShadeReply
		for ctx.Err() == nil {
			in, err := e.o.ShadeWait(ctx, session, reply)
			if err != nil {
				return // sonraki adımda yeniden
			}
			e.mu.Lock()
			up := l.dimmed && e.live[session] == l
			e.mu.Unlock()
			if !up {
				return
			}
			if reply = e.padInput(session, in); reply.State == PadDone {
				return
			}
		}
	}()
}

// padInput ekranda yazılanı ya da seçileni işler.
func (e *Engine) padInput(session uint32, in ShadeInput) ShadeReply {
	switch {
	case in.Choice != "":
		ok, err := e.choose(session, in.Choice)
		if err != nil {
			e.o.Log.Error("ekrandaki seçim kaydedilemedi", "err", err)
			return ShadeReply{State: PadError}
		}
		if ok {
			return ShadeReply{State: PadDone}
		}
		return ShadeReply{}
	case in.Password != "":
		return e.unlock(session, in.Password, in.Action)
	}
	e.mu.Lock()
	defer e.mu.Unlock()
	if l := e.live[session]; l != nil && l.openUntil != 0 && l.openUntil <= e.o.Awake() {
		l.openUntil = 0 // seçim yapılmadı: yeniden parola
		return ShadeReply{}
	}
	return ShadeReply{State: PadKeep}
}

// unlock parolayı doğrular. action boşsa ekranın seçimi açılır, doluysa yalnız o işe izin verilir.
func (e *Engine) unlock(session uint32, password, action string) ShadeReply {
	if action != "" && action != PowerShutdown && action != PowerSwitch {
		return ShadeReply{State: PadError}
	}
	list, err := e.o.Accounts()
	if err != nil {
		e.o.Log.Warn("Windows hesapları okunamadı", "err", err)
		return ShadeReply{State: PadError}
	}
	e.mu.Lock()
	l := e.live[session]
	if l == nil || !l.dimmed {
		e.mu.Unlock()
		return ShadeReply{}
	}
	sid, name := l.sid, e.nameOf(l.sid, list)
	if a := e.who(sid); a != nil && a.kid {
		name = a.name
	}
	var v Shade
	if a := e.accounts[sid]; a != nil {
		e.padFor(a, &v)
	}
	e.mu.Unlock()
	if action == "" && v.Password == "" { // bu ekran parolayla açılmaz
		return ShadeReply{}
	}
	if e.o.Verify == nil {
		err = authz.ErrUnavailable
	} else {
		err = e.o.Verify("screen:"+sid, password)
	}
	var bad *authz.BadPasswordError
	var locked *authz.LockedOutError
	switch {
	case err == nil && action != "":
		e.mu.Lock()
		l.allowed = e.o.Awake() + powerTime
		e.mu.Unlock()
		e.seal(nil) // başka hesap oturum açma ekranında görünsün
		e.event(Event{Kind: EventPower, Account: name, Action: action})
		return ShadeReply{State: PadAllow, Action: action}
	case err == nil:
		e.mu.Lock()
		l.openUntil = e.o.Awake() + chooseTime
		e.mu.Unlock()
		return ShadeReply{State: PadChoose}
	case errors.As(err, &bad):
		e.event(Event{Kind: EventBadPassword, Account: name})
		if bad.Remaining == 0 {
			return ShadeReply{State: PadWait, Seconds: int(authz.LockoutDuration / time.Second)}
		}
		return ShadeReply{State: PadWrong, Left: bad.Remaining}
	case errors.As(err, &locked):
		return ShadeReply{State: PadWait, Seconds: int((locked.RetryAfter + time.Second - 1) / time.Second)}
	case errors.Is(err, authz.ErrBlank):
		return ShadeReply{State: PadBlank}
	}
	e.o.Log.Warn("ekran parolayla açılamadı", "err", err)
	return ShadeReply{State: PadError}
}

// choose doğru paroladan sonraki seçimi, o an süresi dolmuş kurallara uygular. ok=false: parolanın
// süresi geçmiş.
func (e *Engine) choose(session uint32, choice string) (ok bool, err error) {
	var d time.Duration
	switch choice {
	case ChoiceHalfHour:
		d = 30 * time.Minute
	case ChoiceHour:
		d = time.Hour
	case ChoiceFree, ChoiceParent:
	default:
		return false, ErrInvalid
	}
	x := Event{Kind: EventUnlock, Action: choice}
	e.mu.Lock()
	err = func() error {
		l := e.live[session]
		if l == nil || l.locked || l.openUntil <= e.o.Awake() {
			return nil
		}
		w, a := e.accounts[l.sid], e.who(l.sid)
		if a == nil {
			return nil
		}
		x.Account = a.name
		if err := e.setPaused(a, false); err != nil {
			return err
		}
		wall := e.o.Now().Round(0)
		if choice == ChoiceParent {
			if w.child != ChildAlways { // çocuk yeniden açılana dek sayılmaz
				if err := e.s.saveChild(w.sid, ChildOff); err != nil {
					return err
				}
				e.childChanged(w, ChildOff)
			} else {
				l.parent, l.parentSeen = true, e.o.Awake()
			}
		} else {
			e.roll(a, wall)
			var whole bool
			for _, id := range l.due {
				if r := a.rule(id); r != nil {
					whole = whole || r.whole()
					x.App = r.App.Name
				}
			}
			for i := range a.rules {
				r := &a.rules[i]
				if !slices.Contains(l.due, r.ID) && !(whole && r.whole()) {
					continue
				}
				if err := e.give(a, r, wall, d); err != nil {
					return err
				}
				delete(l.rules, r.ID)
			}
			if l.blocked != nil {
				e.letIn(a, l.blocked, d)
				x.App = l.blocked.Name
			}
			if whole {
				x.App = ""
			}
			if l.onBreak {
				e.skipBreak(a, d)
				l.onBreak = false
			}
			if len(l.due) > 0 {
				e.logExtra(a, x.App, d)
			}
		}
		ok, l.openUntil = true, 0
		return nil
	}()
	e.mu.Unlock()
	if ok && err == nil {
		e.event(x)
		e.changed()
	}
	return ok && err == nil, err
}

// give kuralın en az d kadar daha açık kalmasını sağlar; d 0 ise kuralı bugünlük durdurur.
// Bekleyen ek süre isteği düşer. e.mu altında çağrılır.
func (e *Engine) give(a *account, r *Rule, wall time.Time, d time.Duration) error {
	next := *r
	if v := e.judge(a, *r, wall); d == 0 {
		next.SkipDay = a.day
	} else if v.Skipped || v.Off || v.Endless || v.FreeDay || !v.Over && v.Remaining >= d {
		return nil
	} else {
		if !v.Over {
			d -= v.Remaining
		}
		e.grant(a, &next, wall, d)
	}
	if _, err := e.s.saveRule(a, next); err != nil {
		return err
	}
	*r = next
	e.settle(a, r.ID)
	return nil
}

func (s store) dropAsk(id int64) error {
	_, err := s.db.Exec(`DELETE FROM balance_asks WHERE id = ?`, id)
	return err
}

// share hesabı ortak yapar ya da ortaklıktan çıkarır.
func (s store) share(a *account, on bool) error {
	tx, err := s.db.Begin()
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if _, err := tx.Exec(upsertAccount, a.sid, a.name, a.zone, a.day); err != nil {
		return err
	}
	if _, err := tx.Exec(`UPDATE balance_accounts SET shared = ?1, profile = CASE WHEN ?1 OR child = 0 THEN profile ELSE '' END, child = CASE WHEN ?1 THEN child ELSE 0 END WHERE sid = ?2`, on, a.sid); err != nil {
		return err
	}
	return tx.Commit()
}
