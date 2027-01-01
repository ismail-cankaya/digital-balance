// Package api, motoru `balance.*` sözleşmesiyle (contract/README.md) köprüye açar. Köprü kimliği,
// eşleşmeyi ve parolayı bilir; süreler, kurallar ve ekran motorundur.
package api

import (
	"bufio"
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"sync"
	"time"

	"digitalbalance/contract"
	"digitalbalance/internal/authz"
	"digitalbalance/internal/balance"
	"digitalbalance/internal/lang"
)

const (
	// verifyTimeout: köprü Windows parolasını denerken bekleyebilir.
	verifyTimeout = 30 * time.Second
	// maxQueue, köprü yokken biriken olay sayısıdır; dolunca en eskisi düşer.
	maxQueue = 200
)

// Grace: köprü bu kadar yoksa sayaç durur ve karartma kalkar. Ekranı açacak parolayı yalnız köprü
// bilir; uzaktan kontrol kaldırılırsa kimse kararan ekranda kalmaz. Güncelleme daha kısa sürer.
const Grace = 2 * time.Minute

// Options hizmetin bağımlılıklarıdır.
type Options struct {
	Engine  *balance.Engine
	Version string
	Log     *slog.Logger
	// Language gösterilen dil değişince çağrılır; nil olabilir.
	Language func(code string)
	// Programs, uzaktan kontrolün klasörleri bildirilince çağrılır; nil olabilir.
	Programs func(dirs []string)
	// Stopped sayaç durunca çağrılır: ekranlar açılmalı. nil olabilir.
	Stopped func()
	// Grace 0 ise paketin Grace'i.
	Grace time.Duration
}

// Service köprünün isteklerini yanıtlar ve sayacı köprü varken çalıştırır.
type Service struct {
	o   Options
	e   *balance.Engine
	log *slog.Logger

	mu      sync.Mutex
	link    *link // köprü; yoksa nil
	ready   bool  // köprü durumunu bildirdi: olaylar ona gider
	queue   []contract.Message
	hosting chan struct{} // köprü geldi ya da gitti
}

// New motorun olaylarını bağlar.
func New(o Options) *Service {
	if o.Log == nil {
		o.Log = slog.New(slog.DiscardHandler)
	}
	if o.Grace == 0 {
		o.Grace = Grace
	}
	s := &Service{o: o, e: o.Engine, log: o.Log, hosting: make(chan struct{}, 1)}
	s.e.SetHooks(s.event, func() {
		s.post(contract.Message{V: contract.Version, Event: contract.EventChanged, Data: json.RawMessage("{}")})
	})
	return s
}

// Run ctx bitene kadar sayacı köprü varken çalıştırır.
func (s *Service) Run(ctx context.Context) {
	for {
		if !s.wait(ctx, true, 0) {
			return
		}
		run, stop := context.WithCancel(ctx)
		done := make(chan struct{})
		go func() { defer close(done); s.e.Run(run) }()
		s.log.Info("sayaç çalışıyor")
		for s.wait(ctx, false, 0) && s.wait(ctx, true, s.o.Grace) {
		}
		stop()
		<-done
		if s.o.Stopped != nil {
			s.o.Stopped()
		}
		s.log.Info("sayaç durdu")
		if ctx.Err() != nil {
			return
		}
	}
}

// wait köprünün gelmesini (want) ya da gitmesini bekler; limit dolarsa ya da ctx biterse false.
func (s *Service) wait(ctx context.Context, want bool, limit time.Duration) bool {
	var late <-chan time.Time
	if limit > 0 {
		t := time.NewTimer(limit)
		defer t.Stop()
		late = t.C
	}
	for {
		s.mu.Lock()
		have := s.ready
		s.mu.Unlock()
		if have == want {
			return true
		}
		select {
		case <-ctx.Done():
			return false
		case <-late:
			return false
		case <-s.hosting:
		}
	}
}

func (s *Service) poke() {
	select {
	case s.hosting <- struct{}{}:
	default:
	}
}

// Verify ekranda yazılan parolayı köprüye doğrulatır (balance.Options.Verify).
func (s *Service) Verify(key, password string) error {
	s.mu.Lock()
	l := s.link
	s.mu.Unlock()
	if l == nil {
		return authz.ErrUnavailable
	}
	ctx, cancel := context.WithTimeout(context.Background(), verifyTimeout)
	defer cancel()
	_, err := l.call(ctx, contract.MethodVerify, map[string]string{"key": key, "password": password})
	var e *contract.Error
	if !errors.As(err, &e) {
		if err != nil {
			s.log.Warn("ekrandaki parola doğrulanamadı", "err", err)
			return authz.ErrUnavailable
		}
		return nil
	}
	number := func(k string) int { n, _ := e.Data[k].(float64); return int(n) }
	switch e.Data["reason"] {
	case contract.ReasonBadPassword:
		return &authz.BadPasswordError{Remaining: number("remainingAttempts")}
	case contract.ReasonLockedOut:
		return &authz.LockedOutError{RetryAfter: time.Duration(number("retryAfter")) * time.Second}
	case contract.ReasonBlank:
		return authz.ErrBlank
	case contract.ReasonNotAdmin:
		return authz.ErrNotAdmin
	}
	s.log.Warn("ekrandaki parola doğrulanamadı", "err", err)
	return authz.ErrUnavailable
}

func (s *Service) event(e balance.Event) {
	raw, err := json.Marshal(contract.Event{Kind: e.Kind, Account: e.Account, Kid: e.Kid, App: e.App, Action: e.Action, JumpMs: e.Jump.Milliseconds(),
		Ask: e.Ask, Hours: e.Hours, OffMs: e.Off.Milliseconds(), NewApp: e.NewApp, Task: e.Task, Again: e.Again})
	if err != nil {
		return
	}
	s.post(contract.Message{V: contract.Version, Event: contract.EventLog, Data: raw})
}

// post olayı sıraya koyar; köprü yoksa gelince yollanır. Art arda "değişti" olayları birleşir.
func (s *Service) post(m contract.Message) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if n := len(s.queue); n > 0 && m.Event == contract.EventChanged && s.queue[n-1].Event == m.Event {
		return
	}
	if len(s.queue) >= maxQueue {
		s.queue = s.queue[1:]
	}
	s.queue = append(s.queue, m)
	if s.link != nil && s.ready {
		s.link.poke()
	}
}

// next köprüye yollanacak olaydır.
func (s *Service) next(l *link) (contract.Message, bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.link != l || !s.ready || len(s.queue) == 0 {
		return contract.Message{}, false
	}
	m := s.queue[0]
	s.queue = s.queue[1:]
	return m, true
}

// Serve bir köprü bağlantısını kapanana kadar yanıtlar. Aynı anda tek köprü olur; yenisi öncekinin
// yerine geçer.
func (s *Service) Serve(ctx context.Context, c io.ReadWriteCloser) {
	l := newLink(c)
	defer l.close()
	defer context.AfterFunc(ctx, l.close)()
	s.mu.Lock()
	old := s.link
	s.link, s.ready = l, false
	s.mu.Unlock()
	if old != nil {
		old.close()
	}
	defer func() {
		s.mu.Lock()
		if s.link == l {
			s.link, s.ready = nil, false
		}
		s.mu.Unlock()
		s.poke()
	}()
	go func() {
		for {
			select {
			case <-l.done:
				return
			case <-l.wake:
			}
			for m, ok := s.next(l); ok; m, ok = s.next(l) {
				l.send(m)
			}
		}
	}()
	var busy sync.WaitGroup
	defer busy.Wait()
	sc := bufio.NewScanner(c)
	sc.Buffer(make([]byte, 0, 4096), contract.MaxMessage)
	for sc.Scan() {
		var m contract.Message
		if err := json.Unmarshal(sc.Bytes(), &m); err != nil {
			l.send(contract.Message{V: contract.Version, Error: newErr(contract.CodeInvalid, "mesaj çözülemedi")})
			continue
		}
		if m.Method == "" {
			l.answer(m)
			continue
		}
		busy.Go(func() { l.send(s.handle(ctx, l, m)) })
	}
}

// handle tek isteği yanıtlar.
func (s *Service) handle(ctx context.Context, l *link, m contract.Message) contract.Message {
	out := contract.Message{V: contract.Version, ID: m.ID}
	res, err := s.dispatch(ctx, l, m)
	if err == nil {
		raw, merr := json.Marshal(res)
		if merr == nil {
			out.Result = raw
			return out
		}
		s.log.Error("yanıt yazılamadı", "method", m.Method, "err", merr)
		err = newErr(contract.CodeInternal, "Yanıt hazırlanamadı")
	}
	out.Error = err
	return out
}

func unknown(method string) *contract.Error {
	return newErr(contract.CodeUnknown, "bilinmeyen metot: "+method)
}

func (s *Service) dispatch(ctx context.Context, l *link, m contract.Message) (any, *contract.Error) {
	from := contract.From{}
	if m.From != nil {
		from = *m.From
	}
	if m.Method != contract.MethodHello && (m.V < contract.MinVersion || m.V > contract.Version) {
		return nil, newErr(contract.CodeUpdate, "sözleşme sürümleri uyuşmuyor")
	}
	switch m.Method {
	case contract.MethodHello, contract.MethodImport, contract.MethodHost, contract.MethodAccounts, contract.MethodDescribe, contract.MethodSync:
		if !from.Bridge {
			return nil, newErr(contract.CodeForbidden, "yalnız köprü")
		}
	default:
		s.mu.Lock()
		ready := s.ready
		s.mu.Unlock()
		if !ready { // eski veri taşınmadan yeni kural konmasın
			return nil, newErr(contract.CodeUnavailable, "köprü henüz hazır değil")
		}
		return s.request(ctx, from, m.Method, m.Params)
	}
	switch m.Method {
	case contract.MethodHello:
		done, err := s.e.Imported()
		if err != nil {
			s.log.Error("taşıma durumu okunamadı", "err", err)
			return nil, newErr(contract.CodeInternal, "veritabanı okunamadı")
		}
		return map[string]any{"contract": contract.Version, "minContract": contract.MinVersion, "engine": s.o.Version, "features": []string{contract.FeatureSync}, "imported": done}, nil
	case contract.MethodImport:
		var in contract.Import
		d := json.NewDecoder(bytes.NewReader(m.Params))
		d.UseNumber() // süreler ve numaralar tam kalsın
		if d.Decode(&in) != nil {
			return nil, newErr(contract.CodeInvalid, "params çözülemedi")
		}
		switch err := s.e.Import(in); {
		case errors.Is(err, balance.ErrImported):
			return nil, conflictReason("veri daha önce taşınmış", "imported")
		case errors.Is(err, balance.ErrImport):
			s.log.Error("eski veri alınamadı", "err", err)
			return nil, newErr(contract.CodeInvalid, err.Error())
		case err != nil:
			s.log.Error("eski veri alınamadı", "err", err)
			return nil, newErr(contract.CodeInternal, "eski veri alınamadı")
		}
		s.log.Info("eski veri alındı", "tablo", len(in.Tables))
		return struct{}{}, nil
	case contract.MethodHost:
		return s.host(l, m.Params)
	case contract.MethodAccounts:
		return s.accounts()
	case contract.MethodSync:
		return s.sync(m.Params)
	}
	var p struct {
		Method string          `json:"method"`
		Params json.RawMessage `json:"params"`
	}
	if err := decode(m.Params, &p); err != nil {
		return nil, err
	}
	return map[string]string{"detail": s.detail(p.Method, p.Params)}, nil
}

// host köprünün durumunu alır; ilk bildirimden sonra sayaç çalışır.
func (s *Service) host(l *link, raw json.RawMessage) (any, *contract.Error) {
	var h contract.Host
	if err := decode(raw, &h); err != nil {
		return nil, err
	}
	if done, err := s.e.Imported(); err != nil || !done {
		return nil, conflictReason("önce eski veri taşınmalı", "not_imported")
	}
	if lang.Valid(h.Language) && h.Language != lang.Code() {
		lang.Set(h.Language)
		if s.o.Language != nil {
			s.o.Language(h.Language)
		}
	}
	if s.o.Programs != nil {
		s.o.Programs(h.Programs)
	}
	s.e.SetHost(balance.Host{ParentSet: h.ParentSet, Opener: h.Opener, Revision: h.Revision})
	s.mu.Lock()
	if s.link == l {
		s.ready = true
	}
	s.mu.Unlock()
	l.poke()
	s.poke()
	return struct{}{}, nil
}

// sync öbür bilgisayarların sürelerini alır, buradakileri döner.
func (s *Service) sync(raw json.RawMessage) (any, *contract.Error) {
	var p contract.Sync
	if err := decode(raw, &p); err != nil {
		return nil, err
	}
	list := make([]balance.Elsewhere, 0, len(p.Peers))
	for _, x := range p.Peers {
		if x.UsedSeconds < 0 || x.UsedSeconds > contract.MaxDay || x.ExtraSeconds < 0 || x.ExtraSeconds > contract.MaxDay {
			return nil, newErr(contract.CodeInvalid, "süre bir günü aşamaz")
		}
		list = append(list, balance.Elsewhere{SID: x.SID, Peer: x.Peer, Name: x.Name, Day: x.Day,
			Used: time.Duration(x.UsedSeconds) * time.Second, Extra: time.Duration(x.ExtraSeconds) * time.Second})
	}
	out := []contract.Use{}
	for _, h := range s.e.Sync(list) {
		out = append(out, contract.Use{SID: h.SID, Day: h.Day,
			UsedSeconds: min(int(h.Used/time.Second), contract.MaxDay), ExtraSeconds: min(int(h.Extra/time.Second), contract.MaxDay)})
	}
	return map[string]any{"accounts": out}, nil
}

func (s *Service) accounts() (any, *contract.Error) {
	list, err := s.e.State()
	if err != nil {
		s.log.Error("hesaplar okunamadı", "err", err)
		return nil, newErr(contract.CodeInternal, "Hesaplar okunamadı")
	}
	out := []contract.Account{}
	for _, a := range list {
		out = append(out, contract.Account{SID: a.SID, Name: a.Name, Admin: a.Admin, Kid: a.Kid, Shared: a.Shared,
			Limited: s.e.Limited(a.SID), Current: a.Current || a.Own})
	}
	return map[string]any{"accounts": out, "any": s.e.AnyLimits(), "shutdownLock": s.e.ShutdownLock()}, nil
}
