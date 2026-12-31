package api

import (
	"cmp"
	"encoding/json"
	"fmt"
	"slices"
	"strings"

	"digitalbalance/internal/balance"
)

// hoursDetail saatlerin günlükteki yazımıdır: "1-2-3 09:00-21:00".
func hoursDetail(list []hourWindow) string {
	var out []string
	for i, w := range list {
		if i == 5 {
			out = append(out, "…")
			break
		}
		days := strings.Trim(strings.ReplaceAll(fmt.Sprint(w.Days), " ", "-"), "[]")
		out = append(out, fmt.Sprintf("%.20s %.5s-%.5s", days, w.From, w.To))
	}
	return strings.Join(out, ", ")
}

// detail, köprünün denetim günlüğüne yazılacak hesap ve değişikliktir.
func (s *Service) detail(method string, raw json.RawMessage) string {
	var p params
	if decode(raw, &p) != nil {
		return ""
	}
	if method == "balance.holidays" && p.Holidays != nil {
		var out []string
		for i, h := range *p.Holidays {
			if i == 5 {
				out = append(out, "…")
				break
			}
			out = append(out, fmt.Sprintf("%.10s – %.10s", h.First, h.Last))
		}
		return strings.Join(out, ", ")
	}
	if method == "balance.category" && p.Category != nil {
		name := fmt.Sprintf("%.80s", p.App)
		for _, x := range s.e.Categorized() {
			if x.Keys[0] == p.App {
				name = x.Name
			}
		}
		return name + ": " + categoryText(*p.Category)
	}
	if method == "balance.kidSave" && p.SID == "" {
		return fmt.Sprintf("%.40s, yaş %.5s", p.Name, cmp.Or(p.Age, "yok"))
	}
	list, err := s.e.State()
	if err != nil {
		return ""
	}
	for _, a := range list {
		if a.SID != p.SID && !(p.SID == "" && a.Current && method == "balance.childOn") {
			continue
		}
		who := a.Name
		if app := appName(a, p); app != "" {
			who += ", " + app
		}
		if a.Hours != nil && p.ID != 0 && a.Hours.ID == p.ID {
			who += ", kullanım saati"
		}
		switch method {
		case "balance.hours":
			hours := hoursDetail(p.Windows)
			if p.Closed != nil && len(*p.Closed) > 0 {
				hours = strings.Trim(fmt.Sprintf("%s, kapalı gün %.20s", hours, strings.Trim(strings.ReplaceAll(fmt.Sprint(*p.Closed), " ", "-"), "[]")), ", ")
			}
			return fmt.Sprintf("%s: kullanım saati %s, %s", who, hours, actionName(p.Action))
		case "balance.taskSave":
			return fmt.Sprintf("%s: görev %.60s, %d dk", a.Name, p.Name, p.Minutes)
		case "balance.taskRemove", "balance.taskAnswer":
			for _, t := range a.Tasks {
				if t.ID == p.ID {
					who += ", " + t.Name
				}
			}
			switch {
			case p.Allow == nil:
				return who + ": görev silindi"
			case *p.Allow:
				return who + ": görev onaylandı"
			}
			return who + ": görev onaylanmadı"
		case "balance.breaks":
			if p.Breaks == nil {
				return who
			}
			s := who + ": mola yok"
			if p.Breaks.Every > 0 {
				s = fmt.Sprintf("%s: %d dakikada bir %d dk mola", who, p.Breaks.Every, p.Breaks.Length)
				if p.Breaks.Force {
					s += ", zorunlu"
				}
			}
			if p.Breaks.Eyes {
				s += ", göz dinlendirme"
			}
			return s
		case "balance.homework":
			switch {
			case p.Skip != nil && *p.Skip:
				return who + ": ödev saati bugün uygulanmaz"
			case p.Skip != nil:
				return who + ": ödev saati bugün yeniden uygulanır"
			case len(p.Windows) == 0:
				return who + ": ödev saati kaldırıldı"
			}
			return who + ": ödev saati " + hoursDetail(p.Windows)
		case "balance.exempt":
			if p.Exempt != nil && !*p.Exempt {
				return who + ": yeniden sayılır"
			}
			return who + ": sınıra sayılmaz"
		case "balance.save":
			s := fmt.Sprintf("%s: %d dk, %s", who, p.Minutes, actionName(p.Action))
			if p.OffDays != nil && len(*p.OffDays) > 0 {
				s += fmt.Sprintf(", uygulanmayan gün %.20s", strings.Trim(strings.ReplaceAll(fmt.Sprint(*p.OffDays), " ", "-"), "[]"))
			}
			if p.DayMinutes != nil && slices.ContainsFunc(*p.DayMinutes, func(m int) bool { return m > 0 }) {
				s += fmt.Sprintf(", günlere göre %.60s", strings.Trim(strings.ReplaceAll(fmt.Sprint(*p.DayMinutes), " ", "-"), "[]"))
			}
			return s
		case "balance.share":
			if p.Shared != nil && !*p.Shared {
				return who + ": ortak hesap değil"
			}
			return who + ": ortak hesap"
		case "balance.childOnly":
			if p.On != nil && !*p.On {
				return who + ": süre hep sayılır"
			}
			return who + ": süre yalnız çocuk kullanırken sayılır"
		case "balance.childOn":
			if kid := kidName(list, cmp.Or(p.Profile, a.Profile)); kid != "" {
				return who + ": " + kid + " kullanıyor"
			}
			return who + ": çocuk kullanıyor"
		case "balance.kidSave":
			return fmt.Sprintf("%s: %.40s, yaş %.5s", who, p.Name, cmp.Or(p.Age, "yok"))
		case "balance.kidRemove":
			return who + ": profil silindi"
		case "balance.profile":
			if kid := kidName(list, p.Profile); kid != "" {
				return who + ": " + kid + " profili"
			}
			return who + ": profilsiz"
		case "balance.adopt":
			return who + ": sınırları ve süresi " + cmp.Or(kidName(list, p.Profile), fmt.Sprintf("%.40s", p.Name)) + " kişisine geçti"
		case "balance.gate":
			switch p.Mode {
			case balance.GateAllow:
				return who + ": yalnız izinli uygulamalar açılır"
			case balance.GateApprove:
				return who + ": yeni uygulama izin ister"
			}
			return who + ": engellenmeyen uygulamalar açılır"
		case "balance.appAnswer":
			for _, q := range a.Wants {
				if q.ID == p.Request {
					who += ", " + q.Name
				}
			}
			if p.Allow != nil && *p.Allow {
				return who + ": izin verildi"
			}
			return who + ": izin verilmedi"
		case "balance.gateApp":
			switch rule := p.Rule; {
			case rule == nil:
			case *rule == balance.AppAllowed:
				return who + ": izinli"
			case *rule == balance.AppBlocked:
				return who + ": engelli"
			default:
				return who + ": listeden çıkarıldı"
			}
		case "balance.childOff":
			return who + ": ebeveyn kullanıyor"
		case "balance.answer":
			if p.Minutes == 0 {
				return who + ": ek süre reddedildi"
			}
			return fmt.Sprintf("%s: %d dk ek süre", who, p.Minutes)
		case "balance.skip":
			if p.Skip != nil && !*p.Skip {
				return who + ": yeniden uygula"
			}
			return who + ": bugün uygulama"
		}
		return who
	}
	return ""
}

func kidName(list []balance.AccountState, sid string) string {
	for _, a := range list {
		if a.Kid && a.SID == sid {
			return a.Name
		}
	}
	return ""
}

// appName isteğin uygulamasıdır; bilgisayarın tamamıysa "".
func appName(a balance.AccountState, p params) string {
	for _, r := range a.Rules {
		if len(r.App.Keys) > 0 && (r.ID == p.ID || r.App.Keys[0] == p.App) {
			return r.App.Name
		}
	}
	for _, x := range a.Exempt {
		if x.Keys[0] == p.App {
			return x.Name
		}
	}
	for _, x := range a.Gated {
		if x.Keys[0] == p.App {
			return x.Name
		}
	}
	for _, u := range a.Apps {
		if u.ID == p.App {
			return u.Name
		}
	}
	return p.App
}

// actionName eylemin günlükte görünen adıdır.
func actionName(a string) string {
	switch a {
	case balance.ActionWarn:
		return "uyar"
	case balance.ActionLock:
		return "kilitle"
	case balance.ActionDim:
		return "ekranı karart"
	case balance.ActionSleep:
		return "bilgisayarı uyut"
	}
	return a
}

func categoryText(c string) string {
	switch c {
	case balance.CategoryGame:
		return "oyun"
	case balance.CategoryVideo:
		return "video"
	case balance.CategoryChat:
		return "sohbet"
	case balance.CategoryStudy:
		return "ders"
	case balance.CategoryNone:
		return "kategorisiz"
	}
	return "kendiliğinden"
}
