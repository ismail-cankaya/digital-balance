// Command digitalbalance, Dijital denge motorunun Windows hizmeti, oturum yardımcısı, karartma süreci
// ve onları kuran, kaldıran komuttur.
package main

import (
	"encoding/json"
	"fmt"
	"log/slog"
	"os"

	"digitalbalance/internal/win"
)

// version derlerken verilir: -ldflags "-X main.version=1.0.0"
var version = "dev"

const usage = `Dijital denge

  digitalbalance install     kurar ya da günceller, hizmeti başlatır
  digitalbalance uninstall   kaldırır; sınırlar, profiller ve kayıtlı süreler de silinir
  digitalbalance status      hizmetin durumu
  digitalbalance state       kurulu sürümü JSON olarak yazar
  digitalbalance version

Kurma ve kaldırma yönetici olarak açılmış pencere ister.
`

func main() {
	cmd := ""
	if len(os.Args) > 1 {
		cmd = os.Args[1]
	}
	console := slog.New(slog.NewTextHandler(os.Stderr, nil))
	var err error
	switch cmd {
	case "run":
		err = run()
	case "session", "shade": // hizmet başlatır
		os.Exit(helperMain(cmd, os.Args[2:]))
	case "install":
		if err = win.Install(version, console); err == nil {
			fmt.Println("Kuruldu ve çalışıyor. Ayarları Uzaktan kontrol uygulamasındadır.")
		}
	case "uninstall":
		if err = win.Uninstall(); err == nil {
			fmt.Println("Kaldırıldı.")
		}
	case "status":
		installed, running := win.Running()
		word := map[bool]string{true: "evet", false: "hayır"}
		fmt.Println("Kurulu:   ", word[installed])
		fmt.Println("Çalışıyor:", word[running])
	case "state":
		installed, running := win.Running()
		err = json.NewEncoder(os.Stdout).Encode(map[string]any{"wanted": version, "installed": installed, "running": running, "version": win.InstalledVersion()})
	case "version":
		fmt.Println(version)
	default:
		fmt.Print(usage)
		os.Exit(2)
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "Olmadı:", err)
		os.Exit(1)
	}
}
