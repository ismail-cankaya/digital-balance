package api

import (
	"bufio"
	"context"
	"encoding/json"
	"errors"
	"net"
	"path/filepath"
	"reflect"
	"strings"
	"sync"
	"testing"
	"time"

	"digitalbalance/contract"
	"digitalbalance/internal/authz"
	"digitalbalance/internal/balance"
	"digitalbalance/internal/db"
)

const (
	kidSID    = "S-1-5-21-0-1001"
	parentSID = "S-1-5-21-0-1002"
)

type rig struct {
	t *testing.T
	s *Service
	e *balance.Engine
}

func newRig(t *testing.T, tweak func(*Options)) *rig {
	t.Helper()
	d, err := db.Open(filepath.Join(t.TempDir(), "balance.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { d.Close() })
	r := &rig{t: t}
	r.e, err = balance.OpenFake(d, func(key, password string) error { return r.s.Verify(key, password) }, nil)
	if err != nil {
		t.Fatal(err)
	}
	o := Options{Engine: r.e, Version: "0.0.0-test"}
	if tweak != nil {
		tweak(&o)
	}
	r.s = New(o)
	return r
}

// host köprünün öteki ucudur.
type host struct {
	t      *testing.T
	c      net.Conn
	verify func(key, password string) *contract.Error

	mu     sync.Mutex
	last   int64
	wait   map[int64]chan contract.Message
	events []contract.Message
}

func (r *rig) dial() *host {
	a, b := net.Pipe()
	h := &host{t: r.t, c: a, wait: map[int64]chan contract.Message{}}
	go r.s.Serve(r.t.Context(), b)
	r.t.Cleanup(func() { a.Close() })
	go func() {
		sc := bufio.NewScanner(a)
		sc.Buffer(nil, contract.MaxMessage)
		for sc.Scan() {
			var m contract.Message
			if err := json.Unmarshal(sc.Bytes(), &m); err != nil {
				return
			}
			h.mu.Lock()
			ch := h.wait[m.ID]
			if m.Event != "" {
				h.events = append(h.events, m)
			}
			h.mu.Unlock()
			switch {
			case m.Method == contract.MethodVerify:
				var p struct{ Key, Password string }
				_ = json.Unmarshal(m.Params, &p)
				out := contract.Message{V: 1, ID: m.ID, Result: json.RawMessage("{}")}
				if e := h.verify(p.Key, p.Password); e != nil {
					out.Result, out.Error = nil, e
				}
				go h.write(out)
			case ch != nil && m.Event == "":
				ch <- m
			}
		}
	}()
	return h
}

func (h *host) write(m contract.Message) {
	b, _ := json.Marshal(m)
	h.mu.Lock()
	defer h.mu.Unlock()
	_, _ = h.c.Write(append(b, '\n'))
}

func (h *host) call(from contract.From, method string, params any) (json.RawMessage, *contract.Error) {
	h.t.Helper()
	raw, err := json.Marshal(params)
	if err != nil {
		h.t.Fatal(err)
	}
	ch := make(chan contract.Message, 1)
	h.mu.Lock()
	h.last++
	id := h.last
	h.wait[id] = ch
	h.mu.Unlock()
	h.write(contract.Message{V: contract.Version, ID: id, Method: method, From: &from, Params: raw})
	select {
	case m := <-ch:
		return m.Result, m.Error
	case <-time.After(10 * time.Second):
		h.t.Fatalf("%s yanıtsız", method)
		return nil, nil
	}
}

var (
	bridge = contract.From{Bridge: true}
	admin  = contract.From{Admin: true}
)

func (h *host) must(from contract.From, method string, params any) json.RawMessage {
	h.t.Helper()
	r, err := h.call(from, method, params)
	if err != nil {
		h.t.Fatalf("%s: %v", method, err)
	}
	return r
}

// start boş veriyi taşıyıp köprüyü hazır eder.
func (h *host) start() *host {
	h.t.Helper()
	h.must(bridge, contract.MethodHello, nil)
	_, _ = h.call(bridge, contract.MethodImport, contract.Import{})
	h.must(bridge, contract.MethodHost, contract.Host{Language: "tr"})
	return h
}

// kinds gelen günlük olaylarının türleridir.
func (h *host) kinds() (out []string) {
	h.mu.Lock()
	defer h.mu.Unlock()
	for _, m := range h.events {
		if m.Event == contract.EventLog {
			var e contract.Event
			_ = json.Unmarshal(m.Data, &e)
			out = append(out, e.Kind)
		}
	}
	return out
}

func eventually(t *testing.T, what string, ok func() bool) {
	t.Helper()
	for end := time.Now().Add(10 * time.Second); !ok(); time.Sleep(10 * time.Millisecond) {
		if time.Now().After(end) {
			t.Fatal(what)
		}
	}
}

// strip saate ve güne bağlı alanları siler (ek süre gece yarısını aşmaz); örnekler de böyle yazılmıştır.
func strip(v any, in string) any {
	switch v := v.(type) {
	case map[string]any:
		for k, x := range v {
			if k == "at" || k == "day" || k == "now" || k == "until" ||
				(in == "hours" || in == "homework") && (k == "over" || k == "remainingSeconds" || k == "on" || k == "extraSeconds") {
				delete(v, k)
				continue
			}
			v[k] = strip(x, k)
		}
	case []any:
		for i := range v {
			v[i] = strip(v[i], in)
		}
	}
	return v
}

// Örnekler uzaktan kontrol 6.4.3'ün kendi yanıtlarından kaydedildi: davranış taşınırken değişmedi.
func TestVectors(t *testing.T) {
	raw, err := contract.Vectors.ReadFile("vectors/messages.json")
	if err != nil {
		t.Fatal(err)
	}
	var list []struct {
		From   contract.From   `json:"from"`
		Method string          `json:"method"`
		Params json.RawMessage `json:"params"`
		Detail string          `json:"detail"`
		Result any             `json:"result"`
		Error  *contract.Error `json:"error"`
	}
	if err := json.Unmarshal(raw, &list); err != nil {
		t.Fatal(err)
	}
	if len(list) < 80 {
		t.Fatalf("%d örnek", len(list))
	}
	h := newRig(t, nil).dial().start()
	for i, x := range list {
		if x.Method != contract.MethodPause && x.Method != contract.MethodGive {
			var d struct{ Detail string }
			_ = json.Unmarshal(h.must(bridge, contract.MethodDescribe, map[string]any{"method": x.Method, "params": x.Params}), &d)
			if d.Detail != x.Detail {
				t.Errorf("%d %s günlük %q, beklenen %q", i, x.Method, d.Detail, x.Detail)
			}
		}
		res, e := h.call(x.From, x.Method, x.Params)
		if !reflect.DeepEqual(e, x.Error) {
			t.Errorf("%d %s hata %+v, beklenen %+v", i, x.Method, e, x.Error)
			continue
		}
		if e != nil {
			continue
		}
		var got any
		if err := json.Unmarshal(res, &got); err != nil {
			t.Fatal(err)
		}
		if m, ok := got.(map[string]any); ok && m["accounts"] != nil { // 1.1: örneklerden sonra eklendi
			if m["giveMax"] != float64(balance.MaxExtra) {
				t.Errorf("%d %s giveMax %v", i, x.Method, m["giveMax"])
			}
			if m["adopt"] != true { // 1.3
				t.Errorf("%d %s adopt yok", i, x.Method)
			}
			if m["sites"] != true { // 1.7
				t.Errorf("%d %s sites yok", i, x.Method)
			}
			if m["hoursMax"] != float64(balance.MaxWindows) { // 1.8
				t.Errorf("%d %s hoursMax %v", i, x.Method, m["hoursMax"])
			}
			if m["shutdownLock"] != false { // 1.9
				t.Errorf("%d %s shutdownLock %v", i, x.Method, m["shutdownLock"])
			}
			delete(m, "shutdownLock")
			delete(m, "hoursMax")
			delete(m, "sites")
			delete(m, "giveMax")
			delete(m, "adopt")
		}
		if got = strip(got, ""); !reflect.DeepEqual(got, strip(x.Result, "")) {
			a, _ := json.Marshal(got)
			b, _ := json.Marshal(x.Result)
			t.Errorf("%d %s\n  gelen    %s\n  beklenen %s", i, x.Method, a, b)
		}
	}
}

func TestPermissions(t *testing.T) {
	r := newRig(t, nil)
	h := r.dial()
	if _, err := h.call(admin, "balance.get", nil); err == nil || err.Code != contract.CodeUnavailable {
		t.Errorf("köprü hazır olmadan: %v", err)
	}
	if _, err := h.call(bridge, contract.MethodHost, contract.Host{}); err == nil || err.Data["reason"] != "not_imported" {
		t.Errorf("veri taşınmadan: %v", err)
	}
	h.start()
	none, local := contract.From{}, contract.From{Local: true}
	for m := range methods {
		_, err := h.call(none, m, map[string]any{})
		switch {
		case open[m]:
			if err != nil && err.Data["reason"] == contract.ReasonAdmin {
				t.Errorf("%s yetki istedi", m)
			}
		case localOnly[m]:
			if err == nil || err.Code != contract.CodeUnknown {
				t.Errorf("%s uzaktan: %v", m, err)
			}
		default:
			if err == nil || err.Data["reason"] != contract.ReasonAdmin {
				t.Errorf("%s yetkisiz: %v", m, err)
			}
			if _, err := h.call(local, m, map[string]any{}); err == nil || err.Data["reason"] != contract.ReasonAdmin {
				t.Errorf("%s yerelden yetkisiz: %v", m, err)
			}
		}
	}
	for _, m := range []string{contract.MethodPause, contract.MethodGive, contract.MethodShutdownLock} {
		if _, err := h.call(admin, m, map[string]any{"sid": kidSID, "on": true}); err == nil || err.Data["reason"] != contract.ReasonProof {
			t.Errorf("%s kanıtsız: %v", m, err)
		}
	}
	for _, m := range []string{contract.MethodHello, contract.MethodImport, contract.MethodHost, contract.MethodAccounts, contract.MethodDescribe} {
		if _, err := h.call(admin, m, nil); err == nil || err.Code != contract.CodeForbidden {
			t.Errorf("%s köprü dışından: %v", m, err)
		}
	}
	h.write(contract.Message{V: 9, ID: 900, Method: "balance.get"})
}

func TestShutdownLock(t *testing.T) {
	h := newRig(t, nil).dial().start()
	proof := contract.From{Admin: true, Proof: true}
	if _, err := h.call(proof, contract.MethodShutdownLock, map[string]any{}); err == nil || err.Code != contract.CodeInvalid {
		t.Errorf("on olmadan: %v", err)
	}
	for _, on := range []bool{true, false} {
		var got struct{ ShutdownLock bool }
		if err := json.Unmarshal(h.must(proof, contract.MethodShutdownLock, map[string]any{"on": on}), &got); err != nil || got.ShutdownLock != on {
			t.Errorf("%v: %+v %v", on, got, err)
		}
	}
}

func TestAccounts(t *testing.T) {
	h := newRig(t, nil).dial().start()
	h.must(admin, "balance.save", map[string]any{"sid": kidSID, "minutes": 60, "action": "lock"})
	var got struct {
		Accounts []contract.Account
		Any      bool
	}
	if err := json.Unmarshal(h.must(bridge, contract.MethodAccounts, nil), &got); err != nil {
		t.Fatal(err)
	}
	want := []contract.Account{{SID: kidSID, Name: `TEST\cocuk`, Limited: true}, {SID: parentSID, Name: `TEST\yonetici`, Admin: true}}
	if !got.Any || !reflect.DeepEqual(got.Accounts, want) {
		t.Errorf("%+v", got)
	}
}

func TestVerify(t *testing.T) {
	r := newRig(t, nil)
	if err := r.s.Verify("k", "p"); !errors.Is(err, authz.ErrUnavailable) {
		t.Errorf("köprü yokken: %v", err)
	}
	h := r.dial()
	h.start()
	var answer *contract.Error
	h.verify = func(key, password string) *contract.Error {
		if key != "screen:x" || password != "gizli" {
			t.Errorf("%q %q", key, password)
		}
		return answer
	}
	if err := r.s.Verify("screen:x", "gizli"); err != nil {
		t.Errorf("doğru parola: %v", err)
	}
	reason := func(s string, more map[string]any) *contract.Error {
		d := map[string]any{"reason": s}
		for k, v := range more {
			d[k] = v
		}
		return &contract.Error{Code: contract.CodeForbidden, Data: d}
	}
	answer = reason(contract.ReasonBadPassword, map[string]any{"remainingAttempts": 3})
	var bad *authz.BadPasswordError
	if err := r.s.Verify("screen:x", "gizli"); !errors.As(err, &bad) || bad.Remaining != 3 {
		t.Errorf("yanlış: %v", err)
	}
	answer = reason(contract.ReasonLockedOut, map[string]any{"retryAfter": 90})
	var locked *authz.LockedOutError
	if err := r.s.Verify("screen:x", "gizli"); !errors.As(err, &locked) || locked.RetryAfter != 90*time.Second {
		t.Errorf("kilit: %v", err)
	}
	for s, want := range map[string]error{contract.ReasonBlank: authz.ErrBlank, contract.ReasonNotAdmin: authz.ErrNotAdmin, "başka": authz.ErrUnavailable} {
		answer = reason(s, nil)
		if err := r.s.Verify("screen:x", "gizli"); !errors.Is(err, want) {
			t.Errorf("%s: %v", s, err)
		}
	}
}

// Köprü kısa kopunca sayaç sürer ve olaylar bekler; uzun kopunca durur, gelince yeniden başlar.
func TestBridgeLoss(t *testing.T) {
	var mu sync.Mutex
	stopped := 0
	count := func() int { mu.Lock(); defer mu.Unlock(); return stopped }
	r := newRig(t, func(o *Options) {
		o.Grace, o.Stopped = 400*time.Millisecond, func() { mu.Lock(); stopped++; mu.Unlock() }
	})
	ctx, cancel := context.WithCancel(t.Context())
	done := make(chan struct{})
	go func() { defer close(done); r.s.Run(ctx) }()
	h := r.dial().start()
	h.must(admin, "balance.save", map[string]any{"sid": kidSID, "minutes": 60, "action": "dim"})
	current := func(h *host) bool {
		return strings.Contains(string(h.must(admin, "balance.get", nil)), `"current":true`)
	}
	eventually(t, "sayaç başlamadı", func() bool { return current(h) })
	h.c.Close()
	eventually(t, "kopma görülmedi", func() bool { r.s.mu.Lock(); defer r.s.mu.Unlock(); return r.s.link == nil })
	if err := r.e.Ask(kidSID, 1); err != nil {
		t.Fatal(err)
	}
	h = r.dial().start()
	eventually(t, "bekleyen olay gelmedi", func() bool { return strings.Contains(strings.Join(h.kinds(), " "), "ask") })
	if count() != 0 {
		t.Error("kısa kopmada durdu")
	}
	h.c.Close()
	eventually(t, "uzun kopmada durmadı", func() bool { return count() == 1 })
	h = r.dial().start()
	eventually(t, "yeniden başlamadı", func() bool { return current(h) })
	cancel()
	<-done
	if count() != 2 {
		t.Errorf("kapanışta ekranlar açılmadı: %d", count())
	}
}
