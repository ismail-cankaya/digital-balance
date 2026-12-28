//go:build !windows

package main

import (
	"fmt"
	"os"
)

func main() {
	fmt.Fprintln(os.Stderr, "digitalbalance yalnız Windows'ta çalışır")
	os.Exit(1)
}
