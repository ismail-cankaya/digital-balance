//go:build windows

package win

import (
	"errors"
	"fmt"
	"io"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"time"

	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/registry"
	"golang.org/x/sys/windows/svc"
	"golang.org/x/sys/windows/svc/mgr"

	"digitalbalance/internal/seal"
	"digitalbalance/internal/secdir"
)

const (
	// ServiceName hizmetin adıdır.
	ServiceName = "DigitalBalance"

	displayName  = "Dijital denge"
	exeName      = "digitalbalance.exe"
	uninstallKey = `SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\DigitalBalance`
	stopWait     = 40 * time.Second
	startWait    = 30 * time.Second
)

// ProgramDir programın klasörüdür.
func ProgramDir() (string, error) {
	d, err := windows.KnownFolderPath(windows.FOLDERID_ProgramFiles, 0)
	return filepath.Join(d, "Digital Balance"), err
}

// DataDir veritabanının ve günlüğün klasörüdür.
func DataDir() (string, error) {
	d, err := windows.KnownFolderPath(windows.FOLDERID_ProgramData, 0)
	return filepath.Join(d, "DigitalBalance"), err
}

// Elevated: süreç yönetici.
func Elevated() bool { return windows.GetCurrentProcessToken().IsElevated() }

// Install programı yerine koyar, hizmeti kurar ve başlatır. Kuruluysa günceller, veriler kalır.
// Yapılamazsa yeni kurulum geri alınır (veri klasörü kalır: eski veri o arada taşınmış olabilir); güncellemede eski sürüm yeniden çalıştırılır.
func Install(version string, log *slog.Logger) (err error) {
	if !Elevated() {
		return ErrNotAdmin
	}
	prog, err := ProgramDir()
	if err != nil {
		return err
	}
	data, err := DataDir()
	if err != nil {
		return err
	}
	m, err := mgr.Connect()
	if err != nil {
		return err
	}
	defer m.Disconnect()
	s, err := m.OpenService(ServiceName)
	fresh := err != nil
	if fresh && !errors.Is(err, windows.ERROR_SERVICE_DOES_NOT_EXIST) {
		return err
	}
	exe := filepath.Join(prog, exeName)
	undo := func() error { return nil }
	if fresh {
		defer func() {
			if err != nil {
				err = errors.Join(err, remove(false))
			}
		}()
	} else {
		defer s.Close()
		defer func() {
			if err != nil { // hangi adımda olursa olsun sınırlar uygulanmadan kalmaz
				err = errors.Join(err, rollback(s, undo))
			}
		}()
		if err := stop(s); err != nil {
			return err
		}
	}
	if err := secdir.Ensure(data, secdir.ProductionOptions()); err != nil {
		return fmt.Errorf("veri klasörü: %w", err)
	}
	if err := os.MkdirAll(prog, 0o755); err != nil {
		return err
	}
	if undo, err = replaceExe(exe); err != nil {
		return fmt.Errorf("program kopyalanamadı: %w", err)
	}
	if fresh {
		s, err = m.CreateService(ServiceName, exe, mgr.Config{StartType: mgr.StartAutomatic, DisplayName: displayName,
			Description: "Bilgisayarın kullanım süresini sayar ve sınırları uygular. Durursa sınırlar uygulanmaz."}, "run")
		if err != nil {
			return err
		}
		defer s.Close()
	}
	if err := setRecovery(s); errors.Is(err, windows.ERROR_INVALID_LEVEL) {
		log.Warn("bu Windows hizmet kurtarmasını bilmiyor") // Wine
	} else if err != nil {
		return err
	}
	if err := start(s); err != nil {
		return fmt.Errorf("hizmet başlamadı: %w", err)
	}
	// Sürüm en son yazılır: güncelleme geri alınırsa kayıtta eskisi kalır.
	if err := register(prog, exe, version); err != nil {
		return err
	}
	_ = os.Remove(exe + ".old")
	return nil
}

// rollback yarıda kalan güncellemeden eski sürüme döner.
func rollback(s *mgr.Service, undo func() error) error {
	_ = stop(s)
	if err := undo(); err != nil {
		return fmt.Errorf("eski sürüm geri konamadı: %w", err)
	}
	if err := start(s); err != nil {
		return fmt.Errorf("eski sürüm başlatılamadı: %w", err)
	}
	return nil
}

// setRecovery: çökerse yeniden başlar.
func setRecovery(s *mgr.Service) error {
	if err := s.SetRecoveryActions([]mgr.RecoveryAction{
		{Type: mgr.ServiceRestart, Delay: time.Second},
		{Type: mgr.ServiceRestart, Delay: 5 * time.Second},
		{Type: mgr.ServiceRestart, Delay: time.Minute},
	}, 3600); err != nil {
		return err
	}
	return s.SetRecoveryActionsOnNonCrashFailures(true)
}

// replaceExe çalışan programı exe'ye kopyalar; undo eskisini geri koyar. Hata dönse de undo geçerlidir.
func replaceExe(exe string) (undo func() error, err error) {
	undo = func() error { return nil }
	self, err := os.Executable()
	if err != nil {
		return undo, err
	}
	if strings.EqualFold(filepath.Clean(self), exe) {
		return undo, nil
	}
	tmp, old := exe+".new", exe+".old"
	if err := copyFile(self, tmp); err != nil {
		return undo, err
	}
	if err := os.Rename(exe, old); err == nil {
		undo = func() error { return os.Rename(old, exe) }
	} else if !errors.Is(err, os.ErrNotExist) {
		return undo, err
	}
	return undo, os.Rename(tmp, exe)
}

func copyFile(from, to string) error {
	in, err := os.Open(from)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.Create(to)
	if err != nil {
		return err
	}
	_, err = io.Copy(out, in)
	return errors.Join(err, out.Sync(), out.Close())
}

func register(prog, exe, version string) error {
	k, _, err := registry.CreateKey(registry.LOCAL_MACHINE, uninstallKey, registry.SET_VALUE)
	if err != nil {
		return err
	}
	defer k.Close()
	return errors.Join(
		k.SetStringValue("DisplayName", displayName),
		k.SetStringValue("DisplayVersion", version),
		k.SetStringValue("Publisher", "Digital Balance"),
		k.SetStringValue("InstallLocation", prog),
		k.SetStringValue("UninstallString", `"`+exe+`" uninstall`),
		k.SetDWordValue("NoModify", 1), k.SetDWordValue("NoRepair", 1),
	)
}

// Uninstall hizmeti durdurur, sonra ayarlar ve kayıtlar dahil her şeyi siler.
func Uninstall() error {
	if !Elevated() {
		return ErrNotAdmin
	}
	return remove(true)
}

// remove bir adım yapılamazsa ötekileri yine dener.
func remove(data bool) error {
	var errs []error
	note := func(what string, err error) {
		if err != nil {
			errs = append(errs, fmt.Errorf("%s: %w", what, err))
		}
	}
	m, err := mgr.Connect()
	if err != nil {
		return err
	}
	defer m.Disconnect()
	if s, err := m.OpenService(ServiceName); err == nil {
		note("hizmet durdurulamadı", stop(s))
		note("hizmet silinemedi", s.Delete())
		s.Close()
	} else if !errors.Is(err, windows.ERROR_SERVICE_DOES_NOT_EXIST) {
		note("hizmet", err)
	}
	dir, err := DataDir()
	if err != nil {
		return err
	}
	// Hizmet dururken geri koyar; burada kalan, oturumu kapalı hesabın ayarlarıdır.
	note("Windows ayarları geri konamadı", seal.Open(filepath.Join(dir, sealFile), seal.Windows{LoadHives: true}, slog.Default()).Set(nil))
	if data {
		note("veri klasörü", os.RemoveAll(dir))
	}
	if err := registry.DeleteKey(registry.LOCAL_MACHINE, uninstallKey); err != nil && !errors.Is(err, registry.ErrNotExist) {
		note("kaldırma kaydı", err)
	}
	prog, err := ProgramDir()
	if err != nil {
		return err
	}
	removeProgram(prog)
	return errors.Join(errs...)
}

// removeProgram çalışan program kendi dosyasını silemezse Windows'a bırakır.
func removeProgram(dir string) {
	if os.RemoveAll(dir) == nil {
		return
	}
	for _, p := range []string{filepath.Join(dir, exeName), dir} {
		if w, err := windows.UTF16PtrFromString(p); err == nil {
			_ = windows.MoveFileEx(w, nil, windows.MOVEFILE_DELAY_UNTIL_REBOOT)
		}
	}
}

// Running: kurulu hizmet çalışıyor.
func Running() (installed, running bool) {
	h, err := windows.OpenSCManager(nil, nil, windows.SC_MANAGER_CONNECT)
	if err != nil {
		return false, false
	}
	defer windows.CloseServiceHandle(h)
	sh, err := windows.OpenService(h, windows.StringToUTF16Ptr(ServiceName), windows.SERVICE_QUERY_STATUS)
	if err != nil {
		return false, false
	}
	defer windows.CloseServiceHandle(sh)
	var st windows.SERVICE_STATUS
	return true, windows.QueryServiceStatus(sh, &st) == nil && st.CurrentState == windows.SERVICE_RUNNING
}

func stop(s *mgr.Service) error {
	st, err := s.Query()
	if err != nil {
		return err
	}
	if st.State == svc.Stopped {
		return nil
	}
	if st.State != svc.StopPending {
		if _, err := s.Control(svc.Stop); err != nil && !errors.Is(err, windows.ERROR_SERVICE_NOT_ACTIVE) {
			return err
		}
	}
	return waitState(s, svc.Stopped, stopWait)
}

func start(s *mgr.Service) error {
	if err := s.Start(); err != nil {
		return err
	}
	return waitState(s, svc.Running, startWait)
}

func waitState(s *mgr.Service, want svc.State, d time.Duration) error {
	for end := time.Now().Add(d); ; time.Sleep(200 * time.Millisecond) {
		st, err := s.Query()
		if err != nil {
			return err
		}
		if st.State == want {
			return nil
		}
		if want == svc.Running && st.State == svc.Stopped {
			return fmt.Errorf("hizmet durdu (kod %d)", st.Win32ExitCode)
		}
		if time.Now().After(end) {
			return errors.New("hizmet zamanında yanıt vermedi")
		}
	}
}

// ErrNotAdmin: komut yönetici olarak çalıştırılmadı.
var ErrNotAdmin = errors.New("bu komut yönetici olarak açılmış bir pencerede çalıştırılmalı")

// InstalledVersion kurulu sürümdür; kurulu değilse boş.
func InstalledVersion() string {
	k, err := registry.OpenKey(registry.LOCAL_MACHINE, uninstallKey, registry.QUERY_VALUE)
	if err != nil {
		return ""
	}
	defer k.Close()
	v, _, _ := k.GetStringValue("DisplayVersion")
	return v
}
