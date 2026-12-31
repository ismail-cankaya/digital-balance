package helper

import "testing"

func TestSiteOf(t *testing.T) {
	for in, want := range map[string]string{
		"https://www.youtube.com/watch?v=1": "youtube.com",
		"youtube.com":                       "youtube.com",
		"m.YouTube.com/shorts":              "m.youtube.com",
		"http://oyun.example.org:8080/a":    "oyun.example.org",
		"https://a:b@poki.com/tr":           "poki.com",
		"poki.com#x":                        "poki.com",
		"xn--mzik-0ra.com":                  "xn--mzik-0ra.com",
		"https://eba.gov.tr.":               "eba.gov.tr",
		"youtube nasıl açılır":              "",
		"youtube":                           "",
		"":                                  "",
		"chrome://settings":                 "",
		"file:///C:/oyun.com":               "",
		"localhost:3000":                    "",
		"192.168.1.1/oyun.com":              "",
		"a b.com":                           "",
		"-x.com":                            "",
	} {
		if got := siteOf(in); got != want {
			t.Errorf("%q → %q, beklenen %q", in, got, want)
		}
	}
}

func TestTabs(t *testing.T) {
	w := tabs{}
	for i, x := range []struct {
		h     uintptr
		b     *bar
		title string
		want  string
	}{
		{1, nil, "a", ""},
		{1, &bar{"https://youtube.com/1", false}, "Video", "youtube.com"},
		{1, &bar{"eba.gov.tr", true}, "Video", "youtube.com"}, // yazıldı, gidilmedi
		{1, &bar{"", true}, "Video", "youtube.com"},
		{1, nil, "Video 2", "youtube.com"}, // tam ekran
		{2, &bar{"poki.com", false}, "Oyun", "poki.com"},
		{1, &bar{"", true}, "Yeni sekme", ""},
		{1, &bar{"eba.gov.tr", false}, "EBA", "eba.gov.tr"},
		{2, nil, "Oyun", "poki.com"},
	} {
		if got := w.see(x.h, x.b, x.title); got != x.want {
			t.Errorf("%d: %q, beklenen %q", i, got, x.want)
		}
	}
}
