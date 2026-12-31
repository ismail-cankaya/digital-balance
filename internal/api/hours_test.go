package api

import (
	"encoding/json"
	"reflect"
	"strings"
	"testing"

	"digitalbalance/contract"
)

// Kapalı günler (1.8, ADR-0013).
func TestClosedDays(t *testing.T) {
	r := newRig(t, nil)
	h := r.dial().start()
	const sid = kidSID
	save := func(params map[string]any) (map[string]any, *contract.Error) {
		params["sid"], params["action"] = sid, "lock"
		res, err := h.call(admin, "balance.hours", params)
		if err != nil {
			return nil, err
		}
		var out struct {
			HoursMax int `json:"hoursMax"`
			Accounts []struct {
				SID   string         `json:"sid"`
				Hours map[string]any `json:"hours"`
			} `json:"accounts"`
		}
		if err := json.Unmarshal(res, &out); err != nil {
			t.Fatal(err)
		}
		if out.HoursMax != 60 {
			t.Errorf("hoursMax %d", out.HoursMax)
		}
		for _, a := range out.Accounts {
			if a.SID == sid {
				return a.Hours, nil
			}
		}
		t.Fatal("hesap yok")
		return nil, nil
	}
	week := func(days ...int) []map[string]any {
		return []map[string]any{{"days": days, "from": "09:00", "to": "20:00"}}
	}
	got, err := save(map[string]any{"windows": week(1, 2), "closed": []int{6, 7}})
	if err != nil || !reflect.DeepEqual(got["closed"], []any{6.0, 7.0}) || len(got["windows"].([]any)) != 1 {
		t.Fatalf("%v %v", got, err)
	}
	// Eski uygulama kapalı günleri bilmez: saat almayan gün kapalı kalır.
	if got, err = save(map[string]any{"windows": week(1, 7)}); err != nil || !reflect.DeepEqual(got["closed"], []any{6.0}) {
		t.Fatalf("%v %v", got, err)
	}
	// Yalnız kapalı gün de olur, boş liste kaldırır.
	if got, err = save(map[string]any{"windows": []any{}, "closed": []int{7}}); err != nil || len(got["windows"].([]any)) != 0 {
		t.Fatalf("%v %v", got, err)
	}
	if got, err = save(map[string]any{"windows": week(1), "closed": []int{}}); err != nil || got["closed"] != nil {
		t.Fatalf("%v %v", got, err)
	}
	for _, bad := range []map[string]any{
		{"windows": []any{}, "closed": []int{}},
		{"windows": []any{}, "closed": []int{1, 2, 3, 4, 5, 6, 7}},
		{"windows": week(1), "closed": []int{1}},
		{"windows": week(1), "closed": []int{8}},
	} {
		if _, err := save(bad); err == nil || err.Code != contract.CodeInvalid {
			t.Errorf("%v: %v", bad, err)
		}
	}
	raw, _ := json.Marshal(map[string]any{"sid": sid, "action": "lock", "windows": week(1), "closed": []int{6, 7}})
	if d := r.s.detail("balance.hours", raw); !strings.HasSuffix(d, "kullanım saati 1 09:00-20:00, kapalı gün 6-7, kilitle") {
		t.Error(d)
	}
}
