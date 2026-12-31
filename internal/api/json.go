package api

import (
	"fmt"
	"strings"
	"time"

	"digitalbalance/internal/balance"
)

func clockText(m int) string { return fmt.Sprintf("%02d:%02d", m/60, m%60) }

// hourWindow bir kullanım saatidir; days 1 (pazartesi) – 7, saatler "HH:MM".
type hourWindow struct {
	Days []int  `json:"days"`
	From string `json:"from"`
	To   string `json:"to"`
}

// windowsOf istekteki saatleri çevirir; geçersizse nil.
func windowsOf(list []hourWindow) []balance.Window {
	out := make([]balance.Window, 0, len(list))
	for _, w := range list {
		days, ok := balance.DaysOf(w.Days)
		from, err1 := time.Parse("15:04", w.From)
		to, err2 := time.Parse("15:04", w.To)
		if !ok || err1 != nil || err2 != nil {
			return nil
		}
		out = append(out, balance.Window{Days: days, From: from.Hour()*60 + from.Minute(), To: to.Hour()*60 + to.Minute()})
	}
	return out
}

func windowsJSON(ws []balance.Window) []hourWindow {
	list := []hourWindow{}
	for _, w := range ws {
		if w.Closed() { // hours.closed
			continue
		}
		list = append(list, hourWindow{w.Days.List(), clockText(w.From), clockText(w.To)})
	}
	return list
}

// withClosed kapalı günleri saatlere ekler; geçersizse nil. closed gelmediyse (1.7 ve öncesinin
// uygulaması) kapalı günlerden saat almayanlar kapalı kalır.
func withClosed(list []balance.Window, closed *[]int, now balance.Days) []balance.Window {
	if list == nil {
		return nil
	}
	d := now
	if closed != nil {
		x, ok := balance.DaysOf(*closed)
		if !ok {
			return nil
		}
		d = x
	} else {
		for _, w := range list {
			d &^= w.Days
		}
	}
	if d == 0 {
		return list
	}
	return append(list, balance.ClosedOn(d))
}

func usesJSON(list []balance.AppUse) []map[string]any {
	out := make([]map[string]any, 0, len(list))
	for _, u := range list {
		x := map[string]any{"id": u.ID, "name": u.Name, "usedSeconds": int(u.Used / time.Second)}
		if u.Category != "" {
			x["category"] = u.Category
		}
		out = append(out, x)
	}
	return out
}

// hideOthers, bilgisayarın ekranındaki kişiye başkasının kullanımını ve kurallarını göstermez
// ; kalan, hesabın ne olduğu ve sınırı olup olmadığıdır.
func hideOthers(out map[string]any, list []balance.AccountState) {
	accounts := out["accounts"].([]map[string]any)
	for i, a := range list {
		if a.Own {
			continue
		}
		x := map[string]any{"private": true, "limited": a.Limited}
		for _, k := range []string{"sid", "name", "admin", "current", "kid", "profile", "shared", "child"} {
			if v, ok := accounts[i][k]; ok {
				x[k] = v
			}
		}
		accounts[i] = x
	}
}

// ruleJSON, günlük sınırın ve kullanım saatinin ortak alanlarıdır.
func ruleJSON(r balance.RuleState) map[string]any {
	x := map[string]any{"id": r.ID, "action": r.Action, "skipped": r.Skipped}
	verdictJSON(x, r.Verdict)
	if r.Extra > 0 {
		x["extraSeconds"] = int(r.Extra / time.Second)
	}
	if q := r.Ask; q != nil {
		x["request"] = map[string]any{"id": q.ID, "at": q.At.UTC().Format(time.RFC3339), "state": q.State, "minutes": q.Minutes}
	}
	return x
}

func verdictJSON(x map[string]any, v balance.Verdict) {
	x["over"] = v.Over
	if !v.Endless {
		x["remainingSeconds"] = int(v.Remaining / time.Second)
	}
	if !v.Until.IsZero() { // hesabın dilimindeki saat; dilim yazılmaz
		x["until"] = v.Until.Format("2006-01-02T15:04:05")
	}
}

func nowJSON(n balance.Now) map[string]any {
	x := map[string]any{"reason": n.Reason}
	if n.Rule != 0 {
		x["rule"] = n.Rule
		verdictJSON(x, n.Verdict)
	}
	if n.App != "" {
		x["app"] = n.App
	}
	return x
}

func stateJSON(list []balance.AccountState) map[string]any {
	accounts := make([]map[string]any, 0, len(list))
	for _, a := range list {
		rules := make([]map[string]any, 0, len(a.Rules))
		for _, r := range a.Rules {
			x := ruleJSON(r)
			x["minutes"], x["todayMinutes"] = r.Minutes, r.Today
			if r.DayMinutes != (balance.DayMinutes{}) {
				x["dayMinutes"] = r.DayMinutes
			}
			if len(r.App.Keys) > 0 {
				x["app"] = map[string]any{"id": r.App.Keys[0], "name": r.App.Name}
				x["usedSeconds"] = int(r.Used / time.Second)
				if c := r.Category(); c != "" {
					x["category"] = c
				}
			}
			if r.OffDays != 0 {
				x["offDays"] = r.OffDays.List()
			}
			if r.Off {
				x["off"] = true
			}
			if r.Exempt {
				x["exempt"] = true
			}
			rules = append(rules, x)
		}
		exempt := make([]map[string]any, 0, len(a.Exempt))
		for _, e := range a.Exempt {
			exempt = append(exempt, map[string]any{"id": e.Keys[0], "name": e.Name})
		}
		x := map[string]any{"sid": a.SID, "name": a.Name, "admin": a.Admin, "current": a.Current,
			"day": a.Day, "usedSeconds": int(a.Used / time.Second), "rules": rules, "apps": usesJSON(a.Apps), "exempt": exempt, "now": nowJSON(a.Now)}
		if len(a.Elsewhere) > 0 {
			away := []map[string]any{}
			for _, e := range a.Elsewhere {
				away = append(away, map[string]any{"peer": e.Peer, "name": e.Name, "usedSeconds": int(e.Used / time.Second)})
			}
			x["elsewhere"] = away
		}
		if a.Hours != nil { // rules içinde değil: eski uygulama onu günlük sınır sanardı
			h := ruleJSON(*a.Hours)
			h["windows"] = windowsJSON(a.Hours.Hours)
			if d := balance.ClosedDays(a.Hours.Hours); d > 0 { // ayrı alan: eski uygulama onu saat sanardı
				h["closed"] = d.List()
			}
			x["hours"] = h
		}
		if a.Kid {
			x["kid"], x["age"] = true, a.Age
		} else {
			x["profile"] = a.Profile
		}
		if a.Shared {
			x["shared"] = true
			x["child"] = [...]string{"always", "off", "on"}[a.Child]
		}
		gated := make([]map[string]any, 0, len(a.Gated))
		for _, g := range a.Gated {
			gated = append(gated, map[string]any{"id": g.Keys[0], "name": g.Name, "rule": g.Rule})
		}
		wants := make([]map[string]any, 0, len(a.Wants))
		for _, q := range a.Wants {
			wants = append(wants, map[string]any{"id": q.ID, "at": q.At.UTC().Format(time.RFC3339), "app": map[string]any{"id": q.Keys[0], "name": q.Name}})
		}
		x["gate"] = map[string]any{"mode": a.Gate, "apps": gated, "requests": wants}
		study := map[string]any{"windows": windowsJSON(a.Homework.Windows)}
		if a.Homework.On {
			study["on"], study["until"] = true, a.Homework.Until.Format("2006-01-02T15:04:05")
		}
		if a.Homework.Skipped {
			study["skipped"] = true
		}
		x["homework"], x["breaks"] = study, a.Breaks
		tasks := make([]map[string]any, 0, len(a.Tasks))
		for _, t := range a.Tasks {
			y := map[string]any{"id": t.ID, "name": t.Name, "minutes": t.Minutes, "daily": t.Daily}
			if t.App != "" {
				y["app"] = t.App
			}
			if t.State != "" {
				y["state"] = t.State
			}
			tasks = append(tasks, y)
		}
		x["tasks"] = tasks
		if a.Paused {
			x["paused"] = true
		}
		if a.Ahead {
			x["clockBehind"] = true
		}
		if a.Zone != "" {
			x["zone"] = a.Zone
		}
		accounts = append(accounts, x)
	}
	return map[string]any{"accounts": accounts}
}

// shortName hesabın bilgisayar adı olmadan yazımıdır.
func shortName(account string) string { return account[strings.LastIndexByte(account, '\\')+1:] }
