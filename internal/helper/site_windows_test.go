//go:build windows

package helper

import (
	"fmt"
	"net"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
	"syscall"
	"testing"
	"time"
	"unsafe"

	"golang.org/x/sys/windows"
)

// TestBrowser gerçek tarayıcıyla: DIGITAL_BALANCE_BROWSER tarayıcının .exe yolu. Pencereler ayrı
// bir masaüstünde açılır, ekranda görünmez.
func TestBrowser(t *testing.T) {
	exe := os.Getenv("DIGITAL_BALANCE_BROWSER")
	if exe == "" {
		t.Skip("DIGITAL_BALANCE_BROWSER verilmedi")
	}
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/html")
		fmt.Fprintf(w, "<title>%s</title><input value='sayfa.example.net'>%s", strings.Split(r.Host, ".")[0], strings.Repeat("<p><button>x</button></p>", 3000))
	}))
	defer srv.Close()
	_, port, _ := net.SplitHostPort(srv.Listener.Addr().String())

	name, _ := windows.UTF16PtrFromString(fmt.Sprintf("dbtest%d", os.Getpid()))
	desk, _, err := modUser32.NewProc("CreateDesktopW").Call(uintptr(unsafe.Pointer(name)), 0, 0, 0, 0x10000000, 0)
	if desk == 0 {
		t.Fatal(err)
	}
	defer modUser32.NewProc("CloseDesktop").Call(desk)
	start := func(args ...string) {
		t.Helper()
		line, _ := windows.UTF16PtrFromString(windows.ComposeCommandLine(append([]string{exe, "--user-data-dir=" + profile(t), "--no-first-run",
			"--no-default-browser-check", "--disable-sync", "--host-resolver-rules=MAP * 127.0.0.1"}, args...)))
		var si windows.StartupInfo
		si.Cb, si.Desktop = uint32(unsafe.Sizeof(si)), name
		var pi windows.ProcessInformation
		if err := windows.CreateProcess(nil, line, nil, nil, false, 0, nil, nil, &si, &pi); err != nil {
			t.Fatal(err)
		}
		windows.CloseHandle(pi.Thread)
		windows.CloseHandle(pi.Process)
	}
	r := &siteReader{jobs: make(chan siteJob), bars: map[uintptr]*comObj{}, missed: map[uintptr]time.Time{}, tabs: tabs{}}
	go r.run(func() { modUser32.NewProc("SetThreadDesktop").Call(desk) })
	find := func() (h uintptr) {
		cb := syscall.NewCallback(func(w, _ uintptr) uintptr {
			if c := className(w); (c == "Chrome_WidgetWin_1" || c == "MozillaWindowClass") && windowTitle(w) != "" && windows.IsWindowVisible(windows.HWND(w)) {
				h = w
			}
			return 1
		})
		modUser32.NewProc("EnumDesktopWindows").Call(desk, cb, 0)
		return h
	}
	wait := func(want string) uintptr {
		t.Helper()
		var got string
		for end := time.Now().Add(20 * time.Second); time.Now().Before(end); time.Sleep(300 * time.Millisecond) {
			h := find()
			if h == 0 {
				continue
			}
			at := time.Now()
			s, ok := r.ask(h)
			if got = s; ok && s == want {
				t.Logf("%q %v, %q", s, time.Since(at).Round(time.Microsecond), windowTitle(h))
				return h
			}
		}
		t.Fatalf("site %q, beklenen %q", got, want)
		return 0
	}
	start("http://video.example.org:" + port + "/a?b=c")
	h := wait("video.example.org")
	start("http://oyun.example.org:" + port + "/")
	wait("oyun.example.org")
	closeTab(h) // öndeki sekme kapanır
	wait("video.example.org")
	const f11 = 0x7A
	procPostMessageSite.Call(h, 0x0100, f11, 1)
	time.Sleep(2 * time.Second)
	t.Logf("tam ekran %q", r.Site(h))
	wait("video.example.org")
	modUser32.NewProc("PostMessageW").Call(h, wmClose, 0, 0)
	for range 50 {
		if find() == 0 {
			return
		}
		time.Sleep(200 * time.Millisecond)
	}
	t.Error("tarayıcı kapanmadı")
}

var profileDir string

func profile(t *testing.T) string {
	if profileDir == "" {
		profileDir, _ = os.MkdirTemp("", "db-browser")
		t.Cleanup(func() {
			for range 20 { // tarayıcının süreçleri kapanana dek
				if os.RemoveAll(profileDir) == nil {
					return
				}
				time.Sleep(500 * time.Millisecond)
			}
		})
	}
	return profileDir
}
