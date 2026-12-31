//go:build windows

package helper

import (
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"sync"

	"golang.org/x/sys/windows"

	"digitalbalance/internal/apps"
	"digitalbalance/internal/winlist"
)

// maxCachedFiles, sürüm bilgisi saklanan .exe sayısıdır.
const maxCachedFiles = 500

// WindowsApps yüklü uygulamaları ve öndekini tanır.
type WindowsApps struct {
	catalog *apps.Catalog
	sites   *siteReader

	mu    sync.Mutex
	files map[string]winlist.FileInfo
}

func NewWindowsApps(log *slog.Logger) *WindowsApps {
	return &WindowsApps{catalog: apps.NewCatalog(log, apps.Sources()...), files: map[string]winlist.FileInfo{}, sites: newSiteReader()}
}

// fileInfo dosyayı bir kez okur.
func (w *WindowsApps) fileInfo(exe string) winlist.FileInfo {
	key := strings.ToLower(exe)
	w.mu.Lock()
	f, ok := w.files[key]
	w.mu.Unlock()
	if ok {
		return f
	}
	f = winlist.ReadFileInfo(exe)
	w.mu.Lock()
	if len(w.files) >= maxCachedFiles {
		clear(w.files)
	}
	w.files[key] = f
	w.mu.Unlock()
	return f
}

// Front öndeki uygulamadır; masaüstündeyse ok false.
func (w *WindowsApps) Front() (FrontApp, bool) {
	if !w.catalog.Scanned() {
		w.catalog.List(false)
	}
	if shadeInFront() {
		return FrontApp{Shade: true}, true
	}
	f, ok := winlist.Foreground()
	if !ok {
		return FrontApp{}, false
	}
	a, ok := frontApp(f, w.catalog.Match, w.fileInfo)
	a.System = ownFile(f.Exe)
	if ok && isBrowser(f.Exe) {
		a.Site = w.sites.Site(rootOwner(foreground()))
	}
	return a, ok
}

// Resolve listedeki kimliği süre sınırı kimliğine çevirir.
func (w *WindowsApps) Resolve(id string) (FrontApp, error) {
	a, ok := w.catalog.Get(id)
	if ok {
		return listedApp(a, w.fileInfo), nil
	}
	if !w.catalog.Scanned() {
		w.catalog.List(false)
		return FrontApp{}, ErrAppsNotReady
	}
	return FrontApp{}, ErrAppUnknown
}

// Installed listedeki bütün uygulamaların süre sınırı kimlikleridir.
func (w *WindowsApps) Installed() ([]FrontApp, error) {
	list, _ := w.catalog.List(false)
	if !w.catalog.Scanned() {
		return nil, ErrAppsNotReady
	}
	out := make([]FrontApp, 0, len(list))
	for _, a := range list {
		out = append(out, listedApp(a, w.fileInfo))
	}
	return out, nil
}

// ownFile: dosya Windows'un, bu programın ya da uzaktan kontrolün kendisinin.
func ownFile(exe string) bool {
	win, err := windows.GetSystemWindowsDirectory()
	if err != nil {
		return false
	}
	dirs := programDirs()
	if self, err := os.Executable(); err == nil {
		dirs = append(dirs, filepath.Dir(self))
	}
	return systemFile(exe, win, dirs...)
}
