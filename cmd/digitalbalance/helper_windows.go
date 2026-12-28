package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/signal"
	"path/filepath"

	"golang.org/x/sys/windows"

	"digitalbalance/internal/helper"
	"digitalbalance/internal/ipc"
	"digitalbalance/internal/lang"
	"digitalbalance/internal/logging"
	"digitalbalance/internal/secdir"
	"digitalbalance/internal/win"
)

const (
	maxLog  = 1 << 20
	logName = "engine.log"
)

// dataDir korumalı veri klasörünü hazırlar.
func dataDir() (string, error) {
	dir, err := win.DataDir()
	if err != nil {
		return "", err
	}
	return dir, secdir.Ensure(dir, secdir.ProductionOptions())
}

// rotate büyüyen günlüğü baştan başlatır; bir önceki kalır.
func rotate(path string) {
	if st, err := os.Stat(path); err == nil && st.Size() > maxLog {
		_ = os.Rename(path, path+".old")
	}
}

// run hizmettir.
func run() error {
	if !win.Elevated() {
		return win.ErrNotAdmin
	}
	dir, err := dataDir()
	if err != nil {
		return err
	}
	path := filepath.Join(dir, logName)
	rotate(path)
	log, closer, err := logging.Open(path)
	if err != nil {
		return err
	}
	defer closer.Close()
	log.Info("başladı", "sürüm", version)
	defer log.Info("durdu")
	return win.RunService(&win.Engine{Dir: dir, Version: version, Log: log})
}

// helperMain hizmetin oturumda başlattığı iki süreçtir: kullanıcı yetkisiyle yardımcı (session) ve
// SYSTEM yetkisiyle ekranı karartan (shade). Boru kapanınca çıkarlar.
func helperMain(kind string, args []string) int {
	f := flag.NewFlagSet(kind, flag.ContinueOnError)
	pipe := f.String("pipe", "", "hizmetin verdiği boru adı")
	language := f.String("lang", lang.Turkish, "gösterilen yazıların dili (tr, en)")
	if f.Parse(args) != nil {
		return 2
	}
	lang.Set(*language)
	if kind == "session" && !ipc.IsSessionName(*pipe) || kind == "shade" && (!ipc.IsShadeName(*pipe) || !isSystem()) {
		fmt.Fprintln(os.Stderr, "bu komutu Dijital denge hizmeti başlatır")
		return 2
	}
	dir := filepath.Join(os.Getenv("LOCALAPPDATA"), "DigitalBalance")
	if kind == "shade" {
		var err error
		if dir, err = win.DataDir(); err != nil {
			fmt.Fprintln(os.Stderr, err)
			return 1
		}
	}
	path := filepath.Join(dir, kind+".log")
	rotate(path)
	log, closer, err := logging.Open(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, "günlük açılamadı:", err)
		return 1
	}
	defer closer.Close()
	if err := helper.SetDPIAware(); err != nil { // yazılar ekranın ölçeğinde
		log.Warn("DPI farkındalığı ayarlanamadı", "err", err)
	}
	log.Info("başladı", "sürüm", version)
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()
	if kind == "shade" {
		err = helper.Run(ctx, *pipe, helper.ShadeHandler(helper.NewWindowsShade(log), log), ipc.ServerInSession0)
	} else {
		ops := helper.NewWindowsOps()
		defer ops.Close()
		h := helper.WithLanguage(helper.Handler(ops.Lock))
		h = helper.WithBalance(&helper.WindowsBalance{Ops: ops, WindowsApps: helper.NewWindowsApps(log)}, log, h)
		err = helper.Run(ctx, *pipe, h, ipc.ServerInSession0)
	}
	log.Info("durdu", "err", err)
	if err != nil && ctx.Err() == nil && !errors.Is(err, io.EOF) && !errors.Is(err, io.ErrUnexpectedEOF) && !errors.Is(err, os.ErrClosed) {
		return 1
	}
	return 0
}

func isSystem() bool {
	u, err := windows.GetCurrentProcessToken().GetTokenUser()
	return err == nil && u.User.Sid.IsWellKnown(windows.WinLocalSystemSid)
}
