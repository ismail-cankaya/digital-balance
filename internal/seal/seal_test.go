package seal

import (
	"errors"
	"io"
	"log/slog"
	"maps"
	"os"
	"path/filepath"
	"testing"
)

const kid = "S-1-5-21-0-1001"

type fake struct {
	t      *testing.T
	file   string
	values map[Key]uint32
	closed bool // hesabın oturumu kapalı
	broken bool
	writes int
}

func (f *fake) hive(k Key) error {
	if f.closed && k.Root != Machine && k.Root != Power {
		return ErrNoHive
	}
	return nil
}
func (f *fake) Read(k Key) (uint32, bool, error) { v, ok := f.values[k]; return v, ok, f.hive(k) }
func (f *fake) Write(k Key, v uint32) error {
	if _, err := os.Stat(f.file); err != nil && !f.broken {
		f.t.Errorf("%s eski değer saklanmadan yazıldı", k.Name)
	}
	f.writes++
	f.values[k] = v
	return f.hive(k)
}
func (f *fake) Delete(k Key) error { f.writes++; delete(f.values, k); return f.hive(k) }
func (f *fake) Scheme() string     { return "dengeli" }

func rig(t *testing.T) (*fake, func() *Manager) {
	f := &fake{t: t, file: filepath.Join(t.TempDir(), "sealed.json"), values: map[Key]uint32{
		{Machine, system, "shutdownwithoutlogon"}: 1,
		{Power, "dengeli", ButtonAC}:              3,
		{Power, "dengeli", ButtonDC}:              1,
		{kid, explorer, "NoLogoff"}:               0,
	}}
	return f, func() *Manager { return Open(f.file, f, slog.New(slog.NewTextHandler(io.Discard, nil))) }
}

func must(t *testing.T, err error) {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
}

func same(t *testing.T, f *fake, want map[Key]uint32) {
	t.Helper()
	if !maps.Equal(f.values, want) {
		t.Fatalf("eski değerler geri gelmedi:\n%v\n%v", f.values, want)
	}
	if _, err := os.Stat(f.file); !errors.Is(err, os.ErrNotExist) {
		t.Error("dosya kaldı")
	}
}

func TestSealAndRestore(t *testing.T) {
	f, open := rig(t)
	old := maps.Clone(f.values)
	m := open()
	must(t, m.Set(&State{SID: kid}))
	for k, v := range map[Key]uint32{
		{Machine, system, "shutdownwithoutlogon"}: 0, {Machine, system, "HideFastUserSwitching"}: 1,
		{Power, "dengeli", ButtonAC}: 0, {Power, "dengeli", ButtonDC}: 0,
		{kid, explorer, "NoClose"}: 1, {kid, explorer, "NoLogoff"}: 1, {kid, system, "DisableLockWorkstation"}: 1,
	} {
		if f.values[k] != v {
			t.Errorf("%v = %d", k, f.values[k])
		}
	}
	n := f.writes
	must(t, m.Set(&State{SID: kid}))
	if f.writes != n {
		t.Error("aynı durumda yeniden yazıldı")
	}
	must(t, m.Set(nil))
	same(t, f, old)
	if !m.Clean() {
		t.Error("bitmedi")
	}
}

// Oturum kilitliyken başka hesaba geçilebilir, kapatma gizli kalır.
func TestLocked(t *testing.T) {
	f, open := rig(t)
	old := maps.Clone(f.values)
	m := open()
	must(t, m.Set(&State{SID: kid}))
	must(t, m.Set(&State{SID: kid, Locked: true}))
	if _, ok := f.values[Key{Machine, system, "HideFastUserSwitching"}]; ok {
		t.Error("başka hesaba geçilemiyor")
	}
	if f.values[Key{Machine, system, "shutdownwithoutlogon"}] != 0 || f.values[Key{kid, explorer, "NoClose"}] != 0 {
		t.Errorf("%v", f.values)
	}
	must(t, m.Set(nil))
	same(t, f, old)
}

// Elektrik kesildi: yeni süreç eski değerleri dosyadan geri koyar.
func TestCrash(t *testing.T) {
	f, open := rig(t)
	old := maps.Clone(f.values)
	must(t, open().Set(&State{SID: kid}))
	f.closed = true // kimse oturum açmadı
	m := open()
	must(t, m.Set(nil))
	if m.Clean() || f.values[Key{Machine, system, "shutdownwithoutlogon"}] != 1 {
		t.Fatalf("makinenin ayarları hemen dönmeliydi: %v", f.values)
	}
	f.closed = false
	m = open()
	must(t, m.Set(&State{SID: kid})) // yeniden karardı: ilk eski değerler korunur
	must(t, m.Set(nil))
	same(t, f, old)
}

func TestKeepsOthersChange(t *testing.T) {
	f, open := rig(t)
	m := open()
	must(t, m.Set(&State{SID: kid}))
	f.values[Key{Power, "dengeli", ButtonAC}] = 2 // yönetici değiştirdi
	must(t, m.Set(nil))
	if f.values[Key{Power, "dengeli", ButtonAC}] != 2 {
		t.Error("yöneticinin seçimi ezildi")
	}
}

// Eski değer saklanamıyorsa hiçbir ayar değişmez.
func TestNoFileNoChange(t *testing.T) {
	f, open := rig(t)
	old := maps.Clone(f.values)
	f.file, f.broken = filepath.Join(f.file, "yok", "x.json"), true
	m := open()
	if m.Set(&State{SID: kid}) == nil {
		t.Error("hata bekleniyordu")
	}
	if !maps.Equal(f.values, old) {
		t.Error("ayar değişti")
	}
}
