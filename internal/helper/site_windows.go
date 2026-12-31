//go:build windows

package helper

import (
	"errors"
	"runtime"
	"strings"
	"sync"
	"time"
	"unsafe"

	"golang.org/x/sys/windows"
)

var (
	clsidUIAutomation = mustGUID("{FF48DBA4-60EF-4201-AA87-54103EEF594E}")
	iidIUIAutomation  = mustGUID("{30CBE57D-D9D0-452A-AB13-7AC5AC4825EE}")

	oleaut32            = windows.NewLazySystemDLL("oleaut32.dll")
	procVariantClear    = oleaut32.NewProc("VariantClear")
	procGetWindowTextW  = modUser32.NewProc("GetWindowTextW")
	procPostMessageSite = modUser32.NewProc("PostMessageW")
)

const (
	uiaElementFromHandle = 6
	uiaControlWalker     = 14
	walkFirstChild       = 4
	walkNextSibling      = 6
	elementProperty      = 10

	propControlType = 30003
	propAccelerator = 30006
	propFocus       = 30008
	propID          = 30011
	propClass       = 30012
	propValue       = 30045

	typeEdit     = 50004
	typeDocument = 50030

	vtI4   = 3
	vtBSTR = 8
	vtBool = 11

	// maxNodes: adres çubuğu aranırken bakılan parça; sayfanın içine girilmez.
	maxNodes = 600
	// siteWait'ten uzun süren okuma beklenmez.
	siteWait = 1500 * time.Millisecond
	// barRetry: bulunamayan çubuk bu kadar sonra yeniden aranır.
	barRetry = 5 * time.Second

	wmAppCommand    = 0x0319
	appCommandClose = 31
)

var errNoBar = errors.New("adres çubuğu yok")

// siteReader öndeki tarayıcının sitesini kendi iş parçacığında okur.
type siteReader struct {
	jobs chan siteJob
	mu   sync.Mutex
	hwnd uintptr // son yanıt
	last string

	auto, walker *comObj
	bars         map[uintptr]*comObj
	missed       map[uintptr]time.Time
	tabs         tabs
}

type siteJob struct {
	hwnd uintptr
	out  chan string
}

func newSiteReader() *siteReader {
	r := &siteReader{jobs: make(chan siteJob), bars: map[uintptr]*comObj{}, missed: map[uintptr]time.Time{}, tabs: tabs{}}
	go r.run(nil)
	return r
}

// Site pencerenin sitesidir. Tarayıcı geç yanıt verirse son okunan sürer.
func (r *siteReader) Site(hwnd uintptr) string {
	r.mu.Lock()
	defer r.mu.Unlock()
	if s, ok := r.ask(hwnd); ok {
		r.hwnd, r.last = hwnd, s
	}
	if r.hwnd != hwnd {
		return ""
	}
	return r.last
}

func (r *siteReader) ask(hwnd uintptr) (site string, ok bool) {
	j := siteJob{hwnd, make(chan string, 1)}
	t := time.NewTimer(siteWait)
	defer t.Stop()
	select {
	case r.jobs <- j:
	case <-t.C:
		return "", false
	}
	select {
	case s := <-j.out:
		return s, true
	case <-t.C:
		return "", false
	}
}

func (r *siteReader) run(before func()) {
	runtime.LockOSThread()
	if before != nil {
		before()
	}
	if windows.CoInitializeEx(0, windows.COINIT_MULTITHREADED) == nil {
		defer windows.CoUninitialize()
	}
	for j := range r.jobs {
		title := windowTitle(j.hwnd)
		b, err := r.read(j.hwnd)
		if err != nil {
			b = nil
		}
		j.out <- r.tabs.see(j.hwnd, b, title)
	}
}

func (r *siteReader) read(hwnd uintptr) (*bar, error) {
	if e := r.bars[hwnd]; e != nil {
		if b, err := readBar(e); err == nil {
			return b, nil
		}
		e.release()
		delete(r.bars, hwnd)
	}
	if time.Since(r.missed[hwnd]) < barRetry {
		return nil, errNoBar
	}
	if len(r.bars) >= maxTabs || len(r.missed) >= maxTabs {
		for _, e := range r.bars {
			e.release()
		}
		clear(r.bars)
		clear(r.missed)
	}
	e, err := r.find(hwnd)
	if err != nil {
		r.missed[hwnd] = time.Now()
		return nil, err
	}
	delete(r.missed, hwnd)
	r.bars[hwnd] = e
	return readBar(e)
}

func (r *siteReader) open() error {
	if r.walker != nil {
		return nil
	}
	if r.auto == nil {
		if h, _, _ := procCoCreateInstance.Call(uintptr(unsafe.Pointer(&clsidUIAutomation)), 0, clsctxAll, uintptr(unsafe.Pointer(&iidIUIAutomation)), uintptr(unsafe.Pointer(&r.auto))); int32(h) < 0 || r.auto == nil {
			return errNoBar
		}
	}
	return r.auto.call(uiaControlWalker, uintptr(unsafe.Pointer(&r.walker)))
}

// find adres çubuğunu enine arar. Sayfanın kendisine girilmez: hem yavaştır hem oradaki kutu adres
// çubuğu sanılabilir.
func (r *siteReader) find(hwnd uintptr) (*comObj, error) {
	if err := r.open(); err != nil {
		return nil, err
	}
	var root *comObj
	if err := r.auto.call(uiaElementFromHandle, hwnd, uintptr(unsafe.Pointer(&root))); err != nil || root == nil {
		return nil, errNoBar
	}
	queue := []*comObj{root}
	defer func() {
		for _, e := range queue {
			e.release()
		}
	}()
	for n := 0; len(queue) > 0 && n < maxNodes; n++ {
		e := queue[0]
		kind := intProp(e, propControlType)
		if kind == typeEdit && isAddressBar(textProp(e, propClass), textProp(e, propID), textProp(e, propAccelerator)) {
			queue = queue[1:]
			return e, nil
		}
		if kind != typeDocument {
			var c *comObj
			_ = r.walker.call(walkFirstChild, uintptr(unsafe.Pointer(e)), uintptr(unsafe.Pointer(&c)))
			for c != nil && len(queue) < maxNodes {
				queue = append(queue, c)
				var next *comObj
				_ = r.walker.call(walkNextSibling, uintptr(unsafe.Pointer(c)), uintptr(unsafe.Pointer(&next)))
				c = next
			}
			if c != nil {
				c.release()
			}
		}
		queue = queue[1:]
		e.release()
	}
	return nil, errNoBar
}

// isAddressBar: Chromium'un ya da Firefox'un adres çubuğu.
func isAddressBar(class, id, key string) bool {
	return strings.HasPrefix(class, "Omnibox") || id == "urlbar-input" || strings.EqualFold(key, "Ctrl+L")
}

func readBar(e *comObj) (*bar, error) {
	v, err := prop(e, propValue)
	if err != nil {
		return nil, err
	}
	defer v.clear()
	if v.vt != vtBSTR {
		return nil, errNoBar
	}
	f, err := prop(e, propFocus)
	if err != nil {
		return nil, err
	}
	return &bar{text: v.text(), focused: f.vt == vtBool && int16(f.val) != 0}, nil
}

// variant, 64 bit VARIANT'tır.
type variant struct {
	vt  uint16
	_   [3]uint16
	val uintptr
	_   uintptr
}

func (v *variant) clear() { procVariantClear.Call(uintptr(unsafe.Pointer(v))) }

func (v *variant) text() string {
	if v.vt != vtBSTR || v.val == 0 {
		return ""
	}
	return windows.UTF16PtrToString(*(**uint16)(unsafe.Pointer(&v.val)))
}

func prop(e *comObj, id int) (v variant, err error) {
	err = e.call(elementProperty, uintptr(id), uintptr(unsafe.Pointer(&v)))
	return v, err
}

func intProp(e *comObj, id int) int {
	v, err := prop(e, id)
	if err != nil || v.vt != vtI4 {
		return 0
	}
	return int(int32(v.val))
}

func textProp(e *comObj, id int) string {
	v, err := prop(e, id)
	if err != nil {
		return ""
	}
	defer v.clear()
	return v.text()
}

func rootOwner(h uintptr) uintptr {
	const gaRootOwner = 3
	r, _, _ := procGetAncestor.Call(h, gaRootOwner)
	return r
}

func windowTitle(h uintptr) string {
	buf := make([]uint16, 512)
	procGetWindowTextW.Call(h, uintptr(unsafe.Pointer(&buf[0])), uintptr(len(buf)))
	return windows.UTF16ToString(buf)
}

// closeTab tarayıcının öndeki sekmesini kapatır; klavyelerdeki "kapat" tuşuyla aynı iletidir.
func closeTab(h uintptr) {
	procPostMessageSite.Call(h, wmAppCommand, h, appCommandClose<<16)
}
