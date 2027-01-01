// Package seal, ekran karartılmışken Windows'un kendi kapatma yollarını geçici olarak kapatır (ADR-0016).
// Eski değerler değiştirilmeden önce dosyaya yazılır; program yarıda kesilse de geri konur.
package seal

import (
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"os"
	"slices"
	"sync"
)

// ErrNoHive: hesabın kayıt defteri yüklü değil (oturumu kapalı); değeri sonra geri konur.
var ErrNoHive = errors.New("seal: hesabın ayarları yüklü değil")

// State kapatılacak yollardır.
type State struct {
	// SID ekranı karartılmış hesaptır.
	SID string
	// Locked: oturum kilitli. Kapatma yine gizlidir ama başka hesaba geçilebilir: sahibi kendi
	// hesabını açabilmelidir.
	Locked bool
}

// Key bir Windows ayarının yeridir.
type Key struct {
	// Root: Machine, Power ya da hesabın SID'i.
	Root string `json:"root"`
	Path string `json:"path"` // Power'da güç planı
	Name string `json:"name"`
}

// Kökler.
const (
	Machine = "machine"
	Power   = "power"
)

// Power değerlerinin adları.
const (
	ButtonAC = "ac"
	ButtonDC = "dc"
)

// change uygulanan bir değişikliktir.
type change struct {
	Key
	Want uint32 `json:"want"`
	Had  bool   `json:"had"` // önceden vardı, değeri Old
	Old  uint32 `json:"old"`
}

// Platform ayarları okur ve yazar.
type Platform interface {
	Read(k Key) (v uint32, ok bool, err error)
	Write(k Key, v uint32) error
	Delete(k Key) error
	// Scheme geçerli güç planıdır; okunamazsa boş.
	Scheme() string
}

// Manager uygulanan değişiklikleri tutar.
type Manager struct {
	p    Platform
	file string
	log  *slog.Logger

	mu  sync.Mutex
	now []change
}

// Open yarıda kalmış değişiklikleri dosyadan okur; geri koymak için Set(nil) çağrılır.
func Open(file string, p Platform, log *slog.Logger) *Manager {
	m := &Manager{p: p, file: file, log: log}
	raw, err := os.ReadFile(file)
	if err == nil {
		err = json.Unmarshal(raw, &m.now)
	}
	if err != nil && !errors.Is(err, os.ErrNotExist) {
		log.Error("Windows'un eski ayarları okunamadı", "err", err)
	}
	return m
}

const (
	policies = `SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\`
	system   = policies + "System"
	explorer = policies + "Explorer"
)

func (m *Manager) wanted(s *State) (out []change) {
	if s == nil {
		return nil
	}
	set := func(root, path, name string, v uint32) {
		out = append(out, change{Key: Key{root, path, name}, Want: v})
	}
	set(Machine, system, "shutdownwithoutlogon", 0) // oturum açma ekranında kapatma
	if p := m.p.Scheme(); p != "" {                 // kasadaki düğmeye kısa basmak
		set(Power, p, ButtonAC, 0)
		set(Power, p, ButtonDC, 0)
	}
	if s.Locked {
		return out
	}
	set(Machine, system, "HideFastUserSwitching", 1)
	set(s.SID, explorer, "NoClose", 1) // Başlat ve Ctrl+Alt+Del: kapat, yeniden başlat, uyut
	set(s.SID, explorer, "NoLogoff", 1)
	set(s.SID, system, "DisableLockWorkstation", 1)
	return out
}

// Set yolları s'ye göre kapatır; nil hepsini geri açar. Aynı durumda ucuzdur.
func (m *Manager) Set(s *State) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	want := m.wanted(s)
	var errs []error
	keep := m.now[:0:0]
	for _, c := range m.now {
		if slices.ContainsFunc(want, func(w change) bool { return w.Key == c.Key }) {
			keep = append(keep, c)
			continue
		}
		if err := m.restore(c); err != nil {
			keep = append(keep, c) // yeniden denenir
			if !errors.Is(err, ErrNoHive) {
				errs = append(errs, err)
			}
		}
	}
	var fresh []change
	for _, w := range want {
		if slices.ContainsFunc(keep, func(c change) bool { return c.Key == w.Key }) {
			continue
		}
		old, had, err := m.p.Read(w.Key)
		if err != nil {
			errs = append(errs, fmt.Errorf("%s okunamadı: %w", w.Name, err))
			continue
		}
		if had && old == w.Want {
			continue // zaten öyle; geri konacak bir şey yok
		}
		w.Old, w.Had = old, had
		fresh = append(fresh, w)
	}
	next := append(keep, fresh...)
	if !slices.Equal(next, m.now) {
		if err := m.save(next); err != nil { // eski değer saklanamadıysa dokunulmaz
			if m.save(m.now) != nil {
				m.log.Error("Windows'un eski ayarları yazılamadı", "err", err)
			}
			return errors.Join(append(errs, err)...)
		}
		m.now = next
	}
	for _, w := range fresh {
		if err := m.p.Write(w.Key, w.Want); err != nil {
			errs = append(errs, fmt.Errorf("%s yazılamadı: %w", w.Name, err))
		}
	}
	return errors.Join(errs...)
}

// restore eski değeri geri koyar. Bu arada başkası değiştirdiyse onunki kalır.
func (m *Manager) restore(c change) error {
	v, ok, err := m.p.Read(c.Key)
	if err != nil {
		return fmt.Errorf("%s geri konamadı: %w", c.Name, err)
	}
	if !ok || v != c.Want {
		return nil
	}
	if c.Had {
		err = m.p.Write(c.Key, c.Old)
	} else {
		err = m.p.Delete(c.Key)
	}
	if err != nil {
		return fmt.Errorf("%s geri konamadı: %w", c.Name, err)
	}
	return nil
}

// Clean: geri konacak bir şey yok.
func (m *Manager) Clean() bool {
	m.mu.Lock()
	defer m.mu.Unlock()
	return len(m.now) == 0
}

func (m *Manager) save(list []change) error {
	if len(list) == 0 {
		if err := os.Remove(m.file); !errors.Is(err, os.ErrNotExist) {
			return err
		}
		return nil
	}
	raw, err := json.Marshal(list)
	if err != nil {
		return err
	}
	tmp := m.file + ".new"
	f, err := os.OpenFile(tmp, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o600)
	if err != nil {
		return err
	}
	_, err = f.Write(raw)
	if err = errors.Join(err, f.Sync(), f.Close()); err != nil {
		return err
	}
	return os.Rename(tmp, m.file)
}
