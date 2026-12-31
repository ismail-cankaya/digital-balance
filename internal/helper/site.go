package helper

import (
	"net"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
)

// Öndeki tarayıcı sekmesinin sitesi (ADR-0012). Adres çubuğundan yalnız site adı alınır; sayfanın
// adresi ve başlığı ne saklanır ne de bu süreçten çıkar.

// browsers, adres çubuğu okunan tarayıcılardır.
var browsers = []string{"chrome.exe", "msedge.exe", "firefox.exe", "brave.exe", "opera.exe", "vivaldi.exe", "chromium.exe", "browser.exe", "librewolf.exe", "waterfox.exe"}

func isBrowser(exe string) bool {
	return slices.Contains(browsers, strings.ToLower(filepath.Base(exe)))
}

var hostName = regexp.MustCompile(`^([a-z0-9_]([a-z0-9_-]{0,61}[a-z0-9_])?\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$`)

// siteOf adres çubuğundaki metnin sitesidir; arama, yerel sayfa ve sayısal adreste "".
func siteOf(text string) string {
	s := strings.ToLower(strings.TrimSpace(text))
	if scheme, rest, ok := strings.Cut(s, "://"); ok {
		if scheme != "http" && scheme != "https" {
			return ""
		}
		s = rest
	}
	if i := strings.IndexAny(s, `/?#\`); i >= 0 {
		s = s[:i]
	}
	if i := strings.LastIndexByte(s, '@'); i >= 0 {
		s = s[i+1:]
	}
	if h, _, err := net.SplitHostPort(s); err == nil {
		s = h
	}
	s = strings.TrimPrefix(strings.TrimSuffix(s, "."), "www.")
	if len(s) > 253 || !hostName.MatchString(s) {
		return ""
	}
	return s
}

// bar, adres çubuğunun okunan hâlidir.
type bar struct {
	text    string
	focused bool // yazılıyor olabilir
}

type tab struct{ site, title string }

// tabs pencerelerin son sitesidir.
type tabs map[uintptr]tab

const maxTabs = 50

// see pencerenin sitesini döner. Çubuk okunamazsa (tam ekran video) ya da sayfa değişmeden içine
// yazılıyorsa önceki site sürer: yazmak ya da çubuğu silmek süreyi durdurmaz.
func (t tabs) see(h uintptr, b *bar, title string) string {
	old, ok := t[h]
	switch {
	case b == nil:
		return old.site
	case ok && b.focused && title == old.title:
		return old.site
	}
	if !ok && len(t) >= maxTabs {
		clear(t)
	}
	x := tab{siteOf(b.text), title}
	t[h] = x
	return x.site
}
