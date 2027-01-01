//go:build windows

package seal

import (
	"errors"
	"fmt"
	"strings"
	"unsafe"

	"golang.org/x/sys/windows"
	"golang.org/x/sys/windows/registry"
)

var (
	modPowrProf = windows.NewLazySystemDLL("powrprof.dll")
	modAdvapi32 = windows.NewLazySystemDLL("advapi32.dll")

	procGetActiveScheme = modPowrProf.NewProc("PowerGetActiveScheme")
	procSetActiveScheme = modPowrProf.NewProc("PowerSetActiveScheme")
	procRegLoadKey      = modAdvapi32.NewProc("RegLoadKeyW")
	procRegUnLoadKey    = modAdvapi32.NewProc("RegUnLoadKeyW")

	// Güç planında kasadaki düğmenin eylemi; 0: hiçbir şey.
	powerButtons, _      = windows.GUIDFromString("{4f971e89-eebd-4455-a8de-9e59040e7347}")
	powerButtonAction, _ = windows.GUIDFromString("{7648efa3-dd9c-4e3e-b566-50f929386280}")
)

// powerProc bir güç değerini okuyan (PowerRead…) ya da yazan (PowerWrite…) işlemdir.
func powerProc(verb, name string) *windows.LazyProc {
	return modPowrProf.NewProc("Power" + verb + strings.ToUpper(name) + "ValueIndex")
}

// Windows bu bilgisayarın ayarlarıdır. SYSTEM ya da yükseltilmiş yönetici olmalıdır.
type Windows struct {
	// LoadHives: oturumu kapalı hesabın kayıt defteri geçici olarak açılır. Yalnız kaldırırken:
	// hizmet açarsa Windows o sırada oturum açan hesabın ayarlarını yükleyemez.
	LoadHives bool
}

// Scheme geçerli güç planıdır.
func (Windows) Scheme() string {
	var g *windows.GUID
	if r, _, _ := procGetActiveScheme.Call(0, uintptr(unsafe.Pointer(&g))); r != 0 || g == nil {
		return ""
	}
	defer windows.LocalFree(windows.Handle(unsafe.Pointer(g)))
	return g.String()
}

func (w Windows) Read(k Key) (v uint32, ok bool, err error) {
	if k.Root == Power {
		g, err := windows.GUIDFromString(k.Path)
		if err != nil {
			return 0, false, err
		}
		r, _, _ := powerProc("Read", k.Name).Call(0, uintptr(unsafe.Pointer(&g)), uintptr(unsafe.Pointer(&powerButtons)), uintptr(unsafe.Pointer(&powerButtonAction)), uintptr(unsafe.Pointer(&v)))
		if e := windows.Errno(r); e == windows.ERROR_FILE_NOT_FOUND {
			return 0, false, nil // plan silinmiş
		} else if e != 0 {
			return 0, false, e
		}
		return v, true, nil
	}
	err = w.open(k, registry.QUERY_VALUE, func(h registry.Key) error {
		x, _, err := h.GetIntegerValue(k.Name)
		if err == nil {
			v, ok = uint32(x), true
		}
		return err
	})
	if errors.Is(err, registry.ErrNotExist) {
		err = nil
	}
	return v, ok, err
}

func (w Windows) Write(k Key, v uint32) error {
	if k.Root == Power {
		g, err := windows.GUIDFromString(k.Path)
		if err != nil {
			return err
		}
		if r, _, _ := powerProc("Write", k.Name).Call(0, uintptr(unsafe.Pointer(&g)), uintptr(unsafe.Pointer(&powerButtons)), uintptr(unsafe.Pointer(&powerButtonAction)), uintptr(v)); r != 0 {
			return windows.Errno(r)
		}
		if strings.EqualFold(w.Scheme(), k.Path) { // değer ancak plan yeniden seçilince geçerli olur
			if r, _, _ := procSetActiveScheme.Call(0, uintptr(unsafe.Pointer(&g))); r != 0 {
				return windows.Errno(r)
			}
		}
		return nil
	}
	return w.open(k, registry.SET_VALUE|registry.CREATE_SUB_KEY, func(h registry.Key) error { return h.SetDWordValue(k.Name, v) })
}

func (w Windows) Delete(k Key) error {
	if k.Root == Power {
		return nil
	}
	err := w.open(k, registry.SET_VALUE, func(h registry.Key) error { return h.DeleteValue(k.Name) })
	if errors.Is(err, registry.ErrNotExist) {
		return nil
	}
	return err
}

// open anahtarı açar; yazarken yoksa kurar.
func (w Windows) open(k Key, access uint32, do func(registry.Key) error) error {
	root, base := registry.LOCAL_MACHINE, ""
	if k.Root != Machine {
		name, done, err := w.hive(k.Root)
		if err != nil {
			return err
		}
		defer done()
		root, base = registry.USERS, name+`\`
	}
	var h registry.Key
	var err error
	if access&registry.CREATE_SUB_KEY != 0 {
		h, _, err = registry.CreateKey(root, base+k.Path, access|registry.WOW64_64KEY)
	} else {
		h, err = registry.OpenKey(root, base+k.Path, access|registry.WOW64_64KEY)
	}
	if err != nil {
		return err
	}
	defer h.Close()
	return do(h)
}

// hive hesabın HKEY_USERS altındaki adıdır.
func (w Windows) hive(sid string) (name string, done func(), err error) {
	done = func() {}
	if h, err := registry.OpenKey(registry.USERS, sid, registry.QUERY_VALUE); err == nil {
		h.Close()
		return sid, done, nil
	} else if !errors.Is(err, registry.ErrNotExist) {
		return "", done, err
	}
	if !w.LoadHives {
		return "", done, ErrNoHive
	}
	p, err := registry.OpenKey(registry.LOCAL_MACHINE, `SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\`+sid, registry.QUERY_VALUE)
	if err != nil {
		return "", done, err // hesap silinmiş
	}
	defer p.Close()
	dir, _, err := p.GetStringValue("ProfileImagePath")
	if err == nil {
		dir, err = registry.ExpandString(dir)
	}
	if err != nil {
		return "", done, err
	}
	if err := privileges("SeBackupPrivilege", "SeRestorePrivilege"); err != nil {
		return "", done, err
	}
	name = "DigitalBalance-" + sid
	key, _ := windows.UTF16PtrFromString(name)
	file, err := windows.UTF16PtrFromString(dir + `\NTUSER.DAT`)
	if err != nil {
		return "", done, err
	}
	if r, _, _ := procRegLoadKey.Call(uintptr(registry.USERS), uintptr(unsafe.Pointer(key)), uintptr(unsafe.Pointer(file))); r != 0 {
		return "", done, fmt.Errorf("hesabın ayarları açılamadı: %w", windows.Errno(r))
	}
	return name, func() { procRegUnLoadKey.Call(uintptr(registry.USERS), uintptr(unsafe.Pointer(key))) }, nil
}

func privileges(names ...string) error {
	var t windows.Token
	if err := windows.OpenProcessToken(windows.CurrentProcess(), windows.TOKEN_ADJUST_PRIVILEGES|windows.TOKEN_QUERY, &t); err != nil {
		return err
	}
	defer t.Close()
	for _, n := range names {
		tp := windows.Tokenprivileges{PrivilegeCount: 1}
		p, _ := windows.UTF16PtrFromString(n)
		if err := windows.LookupPrivilegeValue(nil, p, &tp.Privileges[0].Luid); err != nil {
			return err
		}
		tp.Privileges[0].Attributes = windows.SE_PRIVILEGE_ENABLED
		if err := windows.AdjustTokenPrivileges(t, false, &tp, 0, nil, nil); err != nil {
			return err
		}
	}
	return nil
}
