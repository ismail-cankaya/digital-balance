// Command digitalbalance-testengine, motorun çekirdeğini bilgisayara dokunmadan bir TCP adresinde
// açar: iki sahte hesap vardır, hiçbir şey kilitlenmez ve karartılmaz. Köprünün ve ekranların
// birlikte çalışma sınamaları içindir; kurulum dosyasına girmez.
//
//	digitalbalance-testengine --data <klasör> [--listen 127.0.0.1:0]
//
// Hazır olunca adresi tek satır yazar; stdin kapanınca durur.
package main

import (
	"context"
	"flag"
	"fmt"
	"io"
	"log/slog"
	"net"
	"os"
	"path/filepath"

	"digitalbalance/internal/api"
	"digitalbalance/internal/balance"
	"digitalbalance/internal/db"
)

func main() {
	data := flag.String("data", "", "veri klasörü (zorunlu)")
	listen := flag.String("listen", "127.0.0.1:0", "yalnız bu bilgisayarın içi")
	flag.Parse()
	if *data == "" {
		flag.Usage()
		os.Exit(2)
	}
	if err := run(*data, *listen); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run(data, listen string) error {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	d, err := db.Open(filepath.Join(data, "data.db"))
	if err != nil {
		return err
	}
	defer d.Close()
	log := slog.New(slog.NewTextHandler(os.Stderr, nil))
	var s *api.Service
	e, err := balance.OpenFake(d, func(key, password string) error { return s.Verify(key, password) }, log)
	if err != nil {
		return err
	}
	s = api.New(api.Options{Engine: e, Version: "0.0.0-test", Log: log})
	l, err := net.Listen("tcp", listen)
	if err != nil {
		return err
	}
	if !l.Addr().(*net.TCPAddr).IP.IsLoopback() {
		return fmt.Errorf("yalnız 127.0.0.1 dinlenebilir")
	}
	context.AfterFunc(ctx, func() { l.Close() })
	go func() { _, _ = io.Copy(io.Discard, os.Stdin); cancel() }()
	done := make(chan struct{})
	go func() { defer close(done); s.Run(ctx) }()
	defer func() { cancel(); <-done }()
	fmt.Println(l.Addr())
	for {
		c, err := l.Accept()
		if err != nil {
			return nil
		}
		go s.Serve(ctx, c)
	}
}
