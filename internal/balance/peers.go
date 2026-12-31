package balance

import "time"

// Elsewhere, aynı kişinin bağlı bir bilgisayardaki süresidir (ADR-0011). Yalnız Day sayılan günse
// sınırdan düşer. Bellekte durur: köprü her eşitlemede hepsini yeniden verir.
type Elsewhere struct {
	SID        string // bu bilgisayardaki hesap
	Peer, Name string // öbür bilgisayarın kimliği ve adı
	Day        string
	Used       time.Duration
	Extra      time.Duration // orada bugün verilen ek süre
}

// Here, hesabın yalnız bu bilgisayarda geçen süresidir; öbür bilgisayara gider.
type Here struct {
	SID, Day    string
	Used, Extra time.Duration
}

// Sync öbür bilgisayarların sürelerini değiştirir ve aynı hesapların buradaki süresini döner.
// Bilinmeyen hesap atlanır.
func (e *Engine) Sync(list []Elsewhere) []Here {
	now := e.o.Now().Round(0)
	e.mu.Lock()
	defer e.mu.Unlock()
	next, out, seen := map[string][]Elsewhere{}, []Here{}, map[string]bool{}
	for _, x := range list {
		a := e.counted(x.SID)
		if a == nil {
			continue
		}
		next[a.sid] = append(next[a.sid], x)
		if seen[x.SID] {
			continue
		}
		seen[x.SID] = true
		e.roll(a, now)
		h := Here{SID: x.SID, Day: a.day, Used: a.used}
		for _, r := range a.rules {
			if r.whole() && !r.hours() && r.ExtraDay == a.day {
				h.Extra = r.Extra
			}
		}
		out = append(out, h)
	}
	e.elsewhere = next
	return out
}

// counted, sid'in süresinin sayıldığı hesaptır: kişiye bağlı hesapta kişi. Ortak hesapta kişi
// değiştiği için hesabın kendisi. e.mu altında.
func (e *Engine) counted(sid string) *account {
	a := e.accounts[sid]
	if a != nil && a.profile != "" && !a.shared {
		if kid := e.accounts[a.profile]; kid != nil {
			return kid
		}
	}
	return a
}

// away, hesabın bugün öbür bilgisayarlardaki süresi ve orada verilen ek süredir. e.mu altında.
func (e *Engine) away(a *account) (used, extra time.Duration) {
	for _, x := range e.elsewhere[a.sid] {
		if x.Day == a.day {
			used += x.Used
			extra += x.Extra
		}
	}
	return used, extra
}

// fill kuralın dışarıdan gelen yanlarını doldurur: tatiller ve öbür bilgisayarda verilen ek süre.
// e.mu altında.
func (e *Engine) fill(a *account, r *Rule) {
	r.cal, r.more = e.holidays, 0
	if r.whole() && !r.hours() {
		_, r.more = e.away(a)
	}
}
