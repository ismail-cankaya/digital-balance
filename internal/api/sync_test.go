package api

import (
	"encoding/json"
	"testing"

	"digitalbalance/contract"
)

func TestSync(t *testing.T) {
	r := newRig(t, nil)
	h := r.dial().start()
	h.must(admin, "balance.save", map[string]any{"sid": kidSID, "minutes": 60, "action": "warn"})
	if _, err := h.call(admin, contract.MethodSync, contract.Sync{}); err == nil || err.Code != contract.CodeForbidden {
		t.Fatalf("yalnız köprü eşitler: %v", err)
	}
	var out struct{ Accounts []contract.Use }
	read := func(raw json.RawMessage) {
		t.Helper()
		if err := json.Unmarshal(raw, &out); err != nil || len(out.Accounts) != 1 || out.Accounts[0].Day == "" {
			t.Fatalf("%s %v", raw, err)
		}
	}
	read(h.must(bridge, contract.MethodSync, contract.Sync{Peers: []contract.Use{{SID: kidSID, Peer: "b", Name: "Salon"}}}))
	read(h.must(bridge, contract.MethodSync, contract.Sync{Peers: []contract.Use{{SID: kidSID, Peer: "b", Name: "Salon", Day: out.Accounts[0].Day, UsedSeconds: 1800}}}))
	var st struct {
		Accounts []struct {
			SID       string
			Rules     []struct{ RemainingSeconds int }
			Elsewhere []contract.Use
		}
	}
	_ = json.Unmarshal(h.must(admin, "balance.get", nil), &st)
	for _, a := range st.Accounts {
		if a.SID == kidSID && (a.Rules[0].RemainingSeconds > 1800 || len(a.Elsewhere) != 1 || a.Elsewhere[0].UsedSeconds != 1800) {
			t.Fatalf("%+v", a)
		}
	}
	if _, err := h.call(bridge, contract.MethodSync, contract.Sync{Peers: []contract.Use{{SID: kidSID, UsedSeconds: contract.MaxDay + 1}}}); err == nil || err.Code != contract.CodeInvalid {
		t.Fatalf("bir günden uzun süre: %v", err)
	}
}
