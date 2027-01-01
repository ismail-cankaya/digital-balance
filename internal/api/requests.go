package api

import (
	"bytes"
	"context"
	"encoding/json"
	"slices"
	"time"

	"digitalbalance/contract"
	"digitalbalance/internal/balance"
)

// holiday, first ile last arasındaki tatildir (ikisi dahil, "2026-01-26").
type holiday struct {
	First string `json:"first"`
	Last  string `json:"last"`
}

type params struct {
	Daily    bool            `json:"daily"`    // balance.taskSave
	Breaks   *balance.Breaks `json:"breaks"`   // balance.breaks
	Back     int             `json:"back"`     // balance.week
	Category *string         `json:"category"` // balance.category
	Allow    *bool           `json:"allow"`    // balance.appAnswer
	Mode     string          `json:"mode"`     // balance.gate
	Rule     *string         `json:"rule"`     // balance.gateApp
	SID      string          `json:"sid"`
	ID       int64           `json:"id"`
	App      string          `json:"app"` // boş: bilgisayarın tamamı
	Minutes  int             `json:"minutes"`
	Action   string          `json:"action"`
	Skip     *bool           `json:"skip"`
	Request  int64           `json:"request"`
	// OffDays: sınırın uygulanmadığı günler; gelmezse değişmez.
	OffDays *[]int `json:"offDays"`
	// DayMinutes: günlerin kendi süresi, pazartesiden; 0: minutes geçer. Gelmezse değişmez.
	DayMinutes *[]int       `json:"dayMinutes"`
	Holidays   *[]holiday   `json:"holidays"`
	Windows    []hourWindow `json:"windows"`
	// Closed: balance.hours'un bütün gün kapalı günleri; gelmezse değişmez.
	Closed *[]int `json:"closed"`
	Exempt *bool  `json:"exempt"`
	Shared *bool  `json:"shared"`
	On     *bool  `json:"on"` // balance.childOnly
	// Name ve Age balance.kidSave ile balance.adopt'un, Profile balance.profile, balance.adopt ve
	// balance.childOn'un.
	Name    string `json:"name"`
	Age     string `json:"age"`
	Profile string `json:"profile"`
}

// Yetki: köprü kimin ne yapabileceğini zaten denetler; motor da ayrıca bakar.
var (
	// open: Yönetici Modu istemez.
	open = set("balance.get", "balance.week", "balance.childOn")
	// localOnly: yalnız bilgisayarın başındaki; kimin istediği ekrandaki hesaptır.
	localOnly = set("balance.ask", "balance.taskDone")
	// proven: her işlem kendi kanıtını ister.
	proven = set(contract.MethodPause, contract.MethodGive, contract.MethodShutdownLock)
)

// methods Yönetici Modu isteyenler dahil bütün isteklerdir.
var methods = set("balance.adopt", "balance.align", "balance.answer", "balance.appAnswer", "balance.ask", "balance.breaks", "balance.category", "balance.childOff", "balance.childOn", "balance.childOnly", "balance.exempt", "balance.gate", "balance.gateApp", "balance.get", "balance.holidays", "balance.homework", "balance.hours", "balance.kidRemove", "balance.kidSave", "balance.profile", "balance.remove", "balance.save", "balance.share", "balance.skip", "balance.taskAnswer", "balance.taskDone", "balance.taskRemove", "balance.taskSave", "balance.week")

func set(ms ...string) map[string]bool {
	out := map[string]bool{}
	for _, m := range ms {
		out[m] = true
	}
	return out
}

func decode(raw json.RawMessage, v any) *contract.Error {
	if len(bytes.TrimSpace(raw)) == 0 {
		return nil
	}
	if json.Unmarshal(raw, v) != nil {
		return newErr(contract.CodeInvalid, "params çözülemedi")
	}
	return nil
}

// request kumandanın ya da bilgisayardaki uygulamanın isteğini işler; yanıt güncel durumdur.
func (s *Service) request(ctx context.Context, from contract.From, method string, raw json.RawMessage) (any, *contract.Error) {
	switch {
	case open[method], localOnly[method] && from.Local:
	case localOnly[method]:
		return nil, unknown(method)
	case proven[method]:
		if !from.Proof {
			return nil, withReason(contract.CodeForbidden, "Parola ya da parmak izi gerekli", contract.ReasonProof)
		}
	case !from.Admin && methods[method]:
		return nil, errAdmin()
	}
	var p params
	if err := decode(raw, &p); err != nil {
		return nil, err
	}
	b := s.e
	var err error
	switch method {
	case "balance.get":
	case "balance.save":
		var days balance.LimitDays
		if p.OffDays != nil {
			d, ok := balance.DaysOf(*p.OffDays)
			if !ok {
				return nil, newErr(contract.CodeInvalid, "offDays 1-7 arası günler olmalı")
			}
			days.Off = &d
		}
		if p.DayMinutes != nil {
			if len(*p.DayMinutes) != 7 {
				return nil, newErr(contract.CodeInvalid, "dayMinutes 7 sayı olmalı")
			}
			days.Minutes = (*balance.DayMinutes)(*p.DayMinutes)
		}
		err = b.SaveLimit(ctx, p.SID, p.App, p.Minutes, p.Action, days)
	case "balance.hours":
		err = b.SaveHours(p.SID, withClosed(windowsOf(p.Windows), p.Closed, b.ClosedDaysOf(p.SID)), p.Action)
	case "balance.exempt":
		if p.Exempt == nil {
			return nil, newErr(contract.CodeInvalid, "exempt gerekli")
		}
		err = b.SetExempt(ctx, p.SID, p.App, *p.Exempt)
	case "balance.share":
		if p.Shared == nil {
			return nil, newErr(contract.CodeInvalid, "shared gerekli")
		}
		err = b.Share(p.SID, *p.Shared)
	case "balance.holidays":
		if p.Holidays == nil {
			return nil, newErr(contract.CodeInvalid, "holidays gerekli")
		}
		list := []balance.Holiday{}
		for _, h := range *p.Holidays {
			list = append(list, balance.Holiday(h))
		}
		err = b.SetHolidays(list)
	case "balance.childOnly":
		if p.On == nil {
			return nil, newErr(contract.CodeInvalid, "on gerekli")
		}
		err = b.SetChildOnly(p.SID, *p.On)
	case "balance.childOn": // sid boşsa ekrandaki hesap
		err = b.SetChild(p.SID, true, p.Profile, from.Admin)
	case "balance.childOff":
		err = b.SetChild(p.SID, false, "", true)
	case "balance.kidSave":
		_, err = b.SaveKid(p.SID, p.Name, p.Age)
	case "balance.kidRemove":
		err = b.RemoveKid(p.SID)
	case "balance.profile":
		err = b.SetProfile(p.SID, p.Profile)
	case "balance.adopt":
		err = b.Adopt(p.SID, p.Profile, p.Name, p.Age)
	case "balance.gate":
		err = b.SetGate(ctx, p.SID, p.Mode)
	case "balance.taskSave":
		err = b.SaveTask(p.SID, balance.Task{ID: p.ID, Name: p.Name, Minutes: p.Minutes, Daily: p.Daily, App: p.App})
	case "balance.taskRemove":
		err = b.RemoveTask(p.SID, p.ID)
	case "balance.taskDone":
		err = b.FinishTask(p.ID)
	case "balance.taskAnswer":
		if p.Allow == nil {
			return nil, newErr(contract.CodeInvalid, "allow gerekli")
		}
		err = b.AnswerTask(p.SID, p.ID, *p.Allow)
	case "balance.breaks":
		if p.Breaks == nil {
			return nil, newErr(contract.CodeInvalid, "breaks gerekli")
		}
		err = b.SetBreaks(p.SID, *p.Breaks)
	case "balance.week":
		return s.week(from, p)
	case "balance.homework":
		switch {
		case p.Skip != nil:
			err = b.SkipHomework(p.SID, *p.Skip)
		case p.Windows == nil:
			return nil, newErr(contract.CodeInvalid, "windows ya da skip gerekli")
		default:
			err = b.SetHomework(p.SID, windowsOf(p.Windows))
		}
	case "balance.category":
		if p.Category == nil {
			return nil, newErr(contract.CodeInvalid, "category gerekli")
		}
		err = b.SetCategory(ctx, p.App, *p.Category)
	case "balance.appAnswer":
		if p.Allow == nil {
			return nil, newErr(contract.CodeInvalid, "allow gerekli")
		}
		err = b.AnswerApp(p.SID, p.Request, *p.Allow)
	case "balance.gateApp":
		if p.Rule == nil {
			return nil, newErr(contract.CodeInvalid, "rule gerekli")
		}
		err = b.SetAppRule(ctx, p.SID, p.App, *p.Rule)
	case "balance.remove":
		err = b.Remove(p.SID, p.ID)
	case "balance.skip":
		if p.Skip == nil {
			return nil, newErr(contract.CodeInvalid, "skip gerekli")
		}
		err = b.Skip(p.SID, p.ID, *p.Skip)
	case "balance.align":
		err = b.Align(p.SID)
	case "balance.ask":
		err = b.Ask("", p.ID)
	case "balance.answer":
		err = b.Answer(p.SID, p.ID, p.Request, p.Minutes)
	case contract.MethodPause:
		if p.On == nil {
			return nil, newErr(contract.CodeInvalid, "on gerekli")
		}
		err = b.Pause(p.SID, *p.On)
	case contract.MethodShutdownLock:
		if p.On == nil {
			return nil, newErr(contract.CodeInvalid, "on gerekli")
		}
		err = b.SetShutdownLock(*p.On)
	case contract.MethodGive:
		err = b.Give(p.SID, p.ID, p.Minutes)
	default:
		return nil, unknown(method)
	}
	if err != nil {
		return nil, s.fail(method, err)
	}
	return s.state(from)
}

// state `balance.get` yanıtıdır; ebeveyn parolasının ve onay anahtarının durumunu köprü ekler.
func (s *Service) state(from contract.From) (any, *contract.Error) {
	b := s.e
	list, err := b.State()
	if err != nil {
		s.log.Error("kullanım okunamadı", "err", err)
		return nil, newErr(contract.CodeInternal, "Kullanım okunamadı")
	}
	out := stateJSON(list)
	if from.Local && !from.Admin {
		hideOthers(out, list)
	} else if doors, err := b.Doors(); err != nil {
		s.log.Warn("açık kapılar okunamadı", "err", err)
	} else {
		l := []map[string]string{}
		for _, d := range doors {
			x := map[string]string{"kind": d.Kind}
			if d.Account != "" {
				x["account"] = shortName(d.Account)
			}
			l = append(l, x)
		}
		out["doors"] = l
	}
	categories := []map[string]any{}
	for _, x := range b.Categorized() {
		categories = append(categories, map[string]any{"id": x.Keys[0], "name": x.Name, "category": x.Category})
	}
	out["categories"], out["week"], out["giveMax"], out["adopt"] = categories, true, balance.MaxExtra, true
	out["shutdownLock"] = b.ShutdownLock()
	out["sites"], out["hoursMax"] = true, balance.MaxWindows
	holidays := []holiday{}
	for _, h := range b.Holidays() {
		holidays = append(holidays, holiday(h))
	}
	out["holidays"] = holidays
	return out, nil
}

// week haftalık özeti döner. Bilgisayarın başındaki, Yönetici Modu kapalıyken yalnız kendi
// süresinin işlediği hesabı görür.
func (s *Service) week(from contract.From, p params) (any, *contract.Error) {
	if from.Local && !from.Admin {
		list, err := s.e.State()
		if err != nil {
			return nil, s.fail("balance.week", err)
		}
		if !slices.ContainsFunc(list, func(a balance.AccountState) bool { return a.SID == p.SID && a.Own }) {
			return nil, errAdmin()
		}
	}
	w, err := s.e.Week(p.SID, p.Back)
	if err != nil {
		return nil, s.fail("balance.week", err)
	}
	days := []map[string]any{}
	for _, d := range w.Days {
		x := map[string]any{"day": d.Day, "usedSeconds": int(d.Used / time.Second)}
		if d.Extra > 0 {
			x["extraSeconds"] = int(d.Extra / time.Second)
		}
		if d.Off > 0 {
			x["offSeconds"] = int(d.Off / time.Second)
		}
		days = append(days, x)
	}
	categories := map[string]int{}
	for c, d := range w.Categories {
		categories[c] = int(d / time.Second)
	}
	return map[string]any{"sid": p.SID, "back": p.Back, "weeksBack": balance.MaxWeeksBack, "days": days, "apps": usesJSON(w.Apps),
		"categories": categories, "previousSeconds": int(w.Previous / time.Second)}, nil
}
