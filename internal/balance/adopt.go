package balance

import (
	"database/sql"
	"maps"
	"slices"
)

// Adopt Windows hesabını kişiye bağlar ve hesapta ne varsa kişiye geçirir: sınırlar, bugünkü süre ve
// ek süre, görevler, izinli uygulamalar, kullanım kaydı. kid boşsa name ve age ile yeni kişi açılır.
// Tek işlemdir: hata olursa hiçbir şey değişmez. İkisinde de olan sınırda kişininki kalır.
func (e *Engine) Adopt(sid, kid, name, age string) error {
	if kid == "" {
		var ok bool
		if name, ok = kidName(name); !ok || age != "" && !slices.Contains(Ages, age) {
			return ErrInvalid
		}
	}
	list, err := e.o.Accounts()
	if err != nil {
		return err
	}
	e.mu.Lock()
	err = e.adopt(sid, kid, name, age, list)
	e.mu.Unlock()
	if err == nil {
		e.changed()
	}
	return err
}

func (e *Engine) adopt(sid, kid, name, age string, list []Account) error {
	a := e.accounts[sid]
	if a == nil {
		i := slices.IndexFunc(list, func(x Account) bool { return x.SID == sid })
		if i < 0 {
			return ErrUnknown
		}
		a = newAccount(sid, list[i].Name)
		e.roll(a, e.o.Now().Round(0))
	}
	if a.kid || a.profile != "" {
		return ErrUnknown
	}
	if !a.shared && !e.otherAdmin(sid, list) {
		return ErrNoOtherAdmin
	}
	to := e.accounts[kid]
	if kid == "" {
		if err := e.kidNameFree("", name); err != nil {
			return err
		}
		var err error
		if to, err = e.newKid(name); err != nil {
			return err
		}
		to.age, to.day = age, e.today(to, e.o.Now().Round(0))
	} else if to == nil || !to.kid {
		return ErrUnknown
	}

	var drop []int64 // kişide zaten olanlar
	for _, r := range a.rules {
		if slices.ContainsFunc(to.rules, func(x Rule) bool { return sameTarget(r, x) }) {
			drop = append(drop, r.ID)
		}
	}
	if len(to.rules)+len(a.rules)-len(drop) > maxRules || len(to.tasks)+len(a.tasks) > maxTasks {
		return ErrTooMany
	}
	day, zone := to.day, to.zone
	if len(a.rules) > 0 && (len(to.rules) == 0 || a.day > to.day) { // saati geri alarak süre kazanılmasın
		day = a.day
		if len(to.rules) == 0 {
			zone = a.zone
		}
	}
	for _, x := range []*account{a, to} { // bellekte sayılan süre de geçsin
		if x == to && kid == "" {
			continue // henüz kayıtlı değil
		}
		if err := e.s.flush(x); err != nil {
			return err
		}
		x.pending = 0
		clear(x.dirty)
	}
	next, err := e.s.adopt(a, to, drop, day, zone)
	if err != nil {
		return err
	}
	src, dst := next[a.sid], next[to.sid]
	for _, x := range []*account{to, a} { // aynı uyarı yeniden verilmesin
		maps.Copy(dst.warned, x.warned)
		maps.Copy(dst.told, x.told)
	}
	dst.passes, dst.rest, dst.reply = to.passes, to.rest, to.reply
	if to.breaks == (Breaks{}) {
		dst.rest = a.rest
	}
	if dst.passes == nil {
		dst.passes = a.passes
	}
	if dst.reply == nil {
		dst.reply = a.reply
	}
	dst.ahead = to.ahead || a.ahead && day == a.day
	e.accounts[a.sid], e.accounts[to.sid] = src, dst
	return nil
}

// adopt taşır ve yeni hâli aynı işlemde okur: kaydedilen ile bellekteki ayrışamaz.
func (s store) adopt(a, to *account, drop []int64, day, zone string) (map[string]*account, error) {
	tx, err := s.db.Begin()
	if err != nil {
		return nil, err
	}
	defer tx.Rollback()
	do := func(query string, args ...any) {
		if err == nil {
			_, err = tx.Exec(query, args...)
		}
	}
	do(`INSERT INTO balance_accounts (sid, name, zone, day, kid, age) VALUES (?, ?, ?, ?, 1, ?)
		ON CONFLICT (sid) DO UPDATE SET kid = 1, age = excluded.age, zone = excluded.zone, day = excluded.day`, to.sid, to.name, zone, day, to.age)
	for _, id := range drop {
		do(`DELETE FROM balance_asks WHERE rule = ?`, id)
		do(`DELETE FROM balance_rules WHERE id = ?`, id)
	}
	do(`UPDATE balance_rules SET sid = ?1, action = CASE WHEN action IN (?3, ?4) THEN action ELSE ?4 END WHERE sid = ?2`, to.sid, a.sid, ActionWarn, ActionDim)
	for _, t := range []string{"balance_usage", "balance_extra"} { // iki hesabın süresi toplanır
		do(`INSERT INTO `+t+` (sid, day, app, ms) SELECT ?1, day, app, ms FROM `+t+` WHERE sid = ?2
			ON CONFLICT (sid, day, app) DO UPDATE SET ms = ms + excluded.ms`, to.sid, a.sid)
		do(`DELETE FROM `+t+` WHERE sid = ?`, a.sid)
	}
	for _, t := range []string{"balance_asks", "balance_tasks", "balance_app_asks"} {
		do(`UPDATE `+t+` SET sid = ? WHERE sid = ?`, to.sid, a.sid)
	}
	if to.gate != GateOpen { // kişinin onay listesi genişlemesin
		do(`DELETE FROM balance_known_apps WHERE sid = ?`, a.sid)
	}
	for _, t := range []string{"balance_exempt", "balance_gate", "balance_known_apps"} {
		do(`UPDATE OR IGNORE `+t+` SET sid = ? WHERE sid = ?`, to.sid, a.sid)
		do(`DELETE FROM `+t+` WHERE sid = ?`, a.sid)
	}
	do(`UPDATE balance_accounts SET
		paused = MAX(balance_accounts.paused, x.paused),
		gate = CASE WHEN balance_accounts.gate = ?3 THEN x.gate ELSE balance_accounts.gate END,
		homework = CASE WHEN balance_accounts.homework = '' THEN x.homework ELSE balance_accounts.homework END,
		homework_skip = CASE WHEN balance_accounts.homework = '' THEN x.homework_skip ELSE balance_accounts.homework_skip END,
		breaks = CASE WHEN balance_accounts.breaks = '' THEN x.breaks ELSE balance_accounts.breaks END
		FROM (SELECT paused, gate, homework, homework_skip, breaks FROM balance_accounts WHERE sid = ?2) AS x
		WHERE balance_accounts.sid = ?1`, to.sid, a.sid, GateOpen)
	do(`UPDATE balance_accounts SET profile = ?, zone = '', paused = 0, gate = ?, homework = '', homework_skip = '', breaks = '' WHERE sid = ?`, to.sid, GateOpen, a.sid)
	if err != nil {
		return nil, err
	}
	next, err := store{s.db, txReader{tx}}.load()
	if err != nil {
		return nil, err
	}
	return next, tx.Commit()
}

type txReader struct{ *sql.Tx }
