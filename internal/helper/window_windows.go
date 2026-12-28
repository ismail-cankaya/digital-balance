//go:build windows

package helper

import (
	"fmt"
	"unsafe"

	"golang.org/x/sys/windows"
)

// Uyarı ve karartma pencerelerinin ortak Windows çağrıları.

var (
	modUser32   = windows.NewLazySystemDLL("user32.dll")
	modWtsapi32 = windows.NewLazySystemDLL("wtsapi32.dll")

	procLockWorkStation            = modUser32.NewProc("LockWorkStation")
	procGetForegroundWindow        = modUser32.NewProc("GetForegroundWindow")
	procSetWindowPos               = modUser32.NewProc("SetWindowPos")
	procGetDC                      = modUser32.NewProc("GetDC")
	procReleaseDC                  = modUser32.NewProc("ReleaseDC")
	procIsWindowVisible            = modUser32.NewProc("IsWindowVisible")
	modGdi32                       = windows.NewLazySystemDLL("gdi32.dll")
	procRegisterClassExW           = modUser32.NewProc("RegisterClassExW")
	procCreateWindowExW            = modUser32.NewProc("CreateWindowExW")
	procDefWindowProcW             = modUser32.NewProc("DefWindowProcW")
	procDestroyWindow              = modUser32.NewProc("DestroyWindow")
	procShowWindow                 = modUser32.NewProc("ShowWindow")
	procGetMessageW                = modUser32.NewProc("GetMessageW")
	procTranslateMessage           = modUser32.NewProc("TranslateMessage")
	procDispatchMessageW           = modUser32.NewProc("DispatchMessageW")
	procPostQuitMessage            = modUser32.NewProc("PostQuitMessage")
	procBeginPaint                 = modUser32.NewProc("BeginPaint")
	procEndPaint                   = modUser32.NewProc("EndPaint")
	procFillRect                   = modUser32.NewProc("FillRect")
	procDrawTextW                  = modUser32.NewProc("DrawTextW")
	procGetClientRect              = modUser32.NewProc("GetClientRect")
	procInvalidateRect             = modUser32.NewProc("InvalidateRect")
	procSetLayeredWindowAttributes = modUser32.NewProc("SetLayeredWindowAttributes")
	procGetDpiForSystem            = modUser32.NewProc("GetDpiForSystem")
	procCreateSolidBrush           = modGdi32.NewProc("CreateSolidBrush")
	procCreateFontW                = modGdi32.NewProc("CreateFontW")
	procSelectObject               = modGdi32.NewProc("SelectObject")
	procSetTextColor               = modGdi32.NewProc("SetTextColor")
	procSetBkMode                  = modGdi32.NewProc("SetBkMode")
	procDeleteObject               = modGdi32.NewProc("DeleteObject")
	procSendMessageTimeoutW        = modUser32.NewProc("SendMessageTimeoutW")
	procLoadCursorW                = modUser32.NewProc("LoadCursorW")
)

const (
	wsPopup          = 0x80000000
	wsExTopmost      = 0x00000008
	wsExToolWindow   = 0x00000080
	wsExNoActivate   = 0x08000000
	wsExLayered      = 0x00080000
	swShowNoActivate = 4
	wmDestroy        = 0x0002
	wmPaint          = 0x000F
	wmClose          = 0x0010
	lwaAlpha         = 0x2
	dtCenter         = 0x1
	dtVCenter        = 0x4
	dtSingleLine     = 0x20
	dtCalcRect       = 0x400
	bkTransparent    = 1

	wmMouseActivate = 0x0021
	wmDisplayChange = 0x007E
	wmLButtonUp     = 0x0202
	wmLayout        = 0x8002 // WM_APP + 2: metin değişti
	maNoActivate    = 3
	smtoAbortIfHung = 0x2
	hwndTopmost     = ^uintptr(0)
	swpNoActivate   = 0x0010
)

type wndClassEx struct {
	size       uint32
	style      uint32
	wndProc    uintptr
	clsExtra   int32
	wndExtra   int32
	instance   windows.Handle
	icon       windows.Handle
	cursor     windows.Handle
	background windows.Handle
	menuName   *uint16
	className  *uint16
	iconSm     windows.Handle
}

type msg struct {
	hwnd    uintptr
	message uint32
	wParam  uintptr
	lParam  uintptr
	time    uint32
	pt      [2]int32
	private uint32
}

type paintStruct struct {
	hdc       uintptr
	erase     int32
	paint     rect
	restore   int32
	incUpdate int32
	reserved  [32]byte
}

type rect struct{ left, top, right, bottom int32 }

// sendWindow pencerenin iletiyi işlemesini bekler; yanıt vermiyorsa false.
func sendWindow(hwnd uintptr, m uint32) bool {
	var res uintptr
	r, _, _ := procSendMessageTimeoutW.Call(hwnd, uintptr(m), 0, 0, smtoAbortIfHung, 2000, uintptr(unsafe.Pointer(&res)))
	return r != 0
}

func dpiScale() func(int) int {
	dpi, _, _ := procGetDpiForSystem.Call()
	if dpi == 0 {
		dpi = 96
	}
	return func(v int) int { return v * int(dpi) / 96 }
}

// WindowsOps, oturumun sesi ve kilididir.
type WindowsOps struct{ audio *coreAudio }

func NewWindowsOps() *WindowsOps { return &WindowsOps{audio: newCoreAudio()} }

func (o *WindowsOps) Close() { o.audio.close() }

// Lock ekranı kilitler.
func (o *WindowsOps) Lock() error {
	if r, _, e := procLockWorkStation.Call(); r == 0 {
		return fmt.Errorf("LockWorkStation: %w", e)
	}
	return nil
}

var procSetProcessDpiAwarenessContext = modUser32.NewProc("SetProcessDpiAwarenessContext")

// SetDPIAware süreci ekranların kendi ölçeğiyle çizer.
func SetDPIAware() error {
	const perMonitorV2 = ^uintptr(3) // DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2
	if r, _, e := procSetProcessDpiAwarenessContext.Call(perMonitorV2); r == 0 {
		return fmt.Errorf("SetProcessDpiAwarenessContext: %w", e)
	}
	return nil
}
