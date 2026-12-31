package balance

import (
	"regexp"
	"slices"
	"strings"
	"time"
)

// Tarayıcıdaki siteler (ADR-0012). Bilinen ya da ebeveynin seçtiği site, tarayıcıdan ayrı bir
// uygulama gibi sayılır; asıl adı "site:<ad>", öteki adları tarayıcınınkilerdir. Öteki siteler
// tarayıcının süresine girer ve adları hiçbir yere yazılmaz.

const (
	siteKey = "site:"
	// insideKey, tarayıcının ayrı sayılan sitelerde geçen süresidir; tarayıcının sınırı onu da sayar.
	insideKey = "in:"
)

var siteName = regexp.MustCompile(`^([a-z0-9_]([a-z0-9_-]{0,61}[a-z0-9_])?\.)+[a-z][a-z0-9-]{0,61}[a-z0-9]$`)

// siteApp, site sınırının uygulamasıdır; id site değilse ok=false.
func siteApp(id string) (App, bool) {
	s, ok := strings.CutPrefix(id, siteKey)
	if !ok || len(s) > 253 || !siteName.MatchString(s) {
		return App{}, false
	}
	return App{Keys: []string{id}, Name: s}, true
}

func (a App) isSite() bool { return len(a.Keys) > 0 && strings.HasPrefix(a.Keys[0], siteKey) }

// browser, sitenin açık olduğu tarayıcıdır.
func (a App) browser() App { return App{Keys: a.Keys[1:], Name: a.In, System: a.System} }

// siteIn öndeki tarayıcının sitesini ayırır. Hesapta kuralı, listede yeri ya da istisnası olan site
// önce gelir, sonra kategorisi seçilen, sonra bilinen; alt adı da olur. e.mu altında.
func (e *Engine) siteIn(a *account, front *App) *App {
	if front == nil || front.Site == "" {
		return front
	}
	x := *front
	x.Site = ""
	if _, ok := siteApp(siteKey + front.Site); !ok || front.isSite() {
		return &x
	}
	chosen := func(id string) bool {
		is := func(y App) bool { return y.Keys[0] == id }
		return slices.ContainsFunc(a.rules, func(r Rule) bool { return !r.whole() && is(r.App) }) ||
			slices.ContainsFunc(a.list, func(g GatedApp) bool { return is(g.App) }) || slices.ContainsFunc(a.exempt, is)
	}
	picked := func(id string) bool {
		return slices.ContainsFunc(e.categorized, func(c Categorized) bool { return c.Keys[0] == id })
	}
	known := func(id string) bool { return knownSites[strings.TrimPrefix(id, siteKey)] != "" }
	for _, f := range []func(string) bool{chosen, picked, known} {
		for s := front.Site; strings.Contains(s, "."); _, s, _ = strings.Cut(s, ".") {
			if id := siteKey + s; f(id) {
				return &App{Keys: append([]string{id}, x.Keys...), Name: s, In: x.Name, System: x.System}
			}
		}
	}
	return &x
}

// siteCategory: kategorisi seçilmemiş ve bilinmeyen site tarayıcının kategorisindedir. e.mu altında.
func (e *Engine) siteCategory(a App) string {
	if c := knownSites[strings.TrimPrefix(a.Keys[0], siteKey)]; c != "" || len(a.Keys) == 1 {
		return c
	}
	return e.categoryOf(a.browser())
}

// inside, uygulama kuralının tarayıcısında ayrı sayılan sitelerin süresidir.
func (a *account) inside(r Rule) (d time.Duration) {
	for i, k := range r.App.Keys {
		if !slices.Contains(r.App.Keys[:i], k) {
			d += a.apps[insideKey+k]
		}
	}
	return d
}

// knownSites, kategorisi bilinen sitelerdir.
var knownSites = func() map[string]string {
	out := map[string]string{}
	for c, list := range map[string]string{
		CategoryGame: `roblox.com minecraft.net fortnite.com poki.com crazygames.com y8.com friv.com miniclip.com kizi.com agame.com
			silvergames.com coolmathgames.com addictinggames.com armorgames.com kongregate.com newgrounds.com itch.io now.gg gameforge.com
			1001oyun.com oyunskor.com kraloyun.com oyungemisi.com oyunkolu.com oyun.com krunker.io slither.io agar.io bloxd.io diep.io
			surviv.io paper-io.com shellshock.io 1v1.lol venge.io zombsroyale.io skribbl.io gartic.io geoguessr.com chess.com lichess.org
			steampowered.com epicgames.com xbox.com games.google.com`,
		CategoryVideo: `youtube.com youtu.be netflix.com twitch.tv kick.com tiktok.com disneyplus.com primevideo.com max.com blutv.com
			exxen.com gain.tv tabii.com puhutv.com dailymotion.com vimeo.com`,
		CategoryChat: `whatsapp.com telegram.org discord.com instagram.com facebook.com messenger.com snapchat.com x.com twitter.com
			threads.net reddit.com omegle.com skype.com`,
		CategoryStudy: `eba.gov.tr meb.gov.tr khanacademy.org khanacademy.org.tr classroom.google.com docs.google.com duolingo.com
			scratch.mit.edu geogebra.org code.org wikipedia.org tdk.gov.tr morpakampus.com okulistik.com wordwall.net kahoot.it
			quizlet.com brainly.com eodev.com zoom.us teams.microsoft.com`,
	} {
		for _, s := range strings.Fields(list) {
			out[s] = c
		}
	}
	return out
}()
