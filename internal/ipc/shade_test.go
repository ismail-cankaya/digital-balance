package ipc

import (
	"context"
	"encoding/json"
	"errors"
	"strings"
	"sync"
	"testing"
	"time"

	"golang.org/x/sys/windows"

	"digitalbalance/internal/protocol"
)

func TestNotifyReachesHandlerWithoutReply(t *testing.T) {
	var mu sync.Mutex
	var got []string
	conn, _, _ := pair(t, func(ctx context.Context, m string, p json.RawMessage) (any, *protocol.Error) {
		mu.Lock()
		got = append(got, m+" "+string(p))
		mu.Unlock()
		return nil, nil
	})
	for i, x := range []string{"0.1", "0.2", "0.3"} {
		if err := conn.Notify("screen.input", map[string]any{"t": "move", "x": json.RawMessage(x), "y": i}); err != nil {
			t.Fatal(err)
		}
	}
	// Ardından gelen çağrı yanıtlanır; bildirimler yanıt üretmediği için id karışmaz.
	if _, err := conn.Call(context.Background(), "echo", nil); err != nil {
		t.Fatal(err)
	}
	mu.Lock()
	defer mu.Unlock()
	want := []string{
		`screen.input {"t":"move","x":0.1,"y":0}`,
		`screen.input {"t":"move","x":0.2,"y":1}`,
		`screen.input {"t":"move","x":0.3,"y":2}`,
		`echo {}`,
	}
	if strings.Join(got, "|") != strings.Join(want, "|") {
		t.Fatalf("işlenen = %v", got)
	}
}

func TestCallUsesContextDeadline(t *testing.T) {
	conn, _, _ := pair(t, func(ctx context.Context, m string, p json.RawMessage) (any, *protocol.Error) {
		time.Sleep(300 * time.Millisecond)
		return map[string]bool{"approved": true}, nil
	})
	conn.Timeout = 100 * time.Millisecond
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	res, err := conn.Call(ctx, "screen.confirm", nil)
	if err != nil || string(res) != `{"approved":true}` {
		t.Fatalf("Call = %s, %v", res, err)
	}
	// Son tarihi olmayan bağlamda Timeout geçerli.
	if _, err := conn.Call(context.Background(), "screen.confirm", nil); !errors.Is(err, ErrTimeout) {
		t.Fatalf("err = %v, want ErrTimeout", err)
	}
}

func TestSystemOnlyDACL(t *testing.T) {
	if systemOnlySDDL != "D:P(A;;GA;;;SY)" {
		t.Fatalf("SDDL = %q", systemOnlySDDL)
	}
	l, err := ListenSystemOnly(RandomShadeName())
	if err != nil {
		t.Fatal(err)
	}
	defer l.Close()
	sd, err := windows.GetSecurityInfo(l.h, windows.SE_KERNEL_OBJECT, windows.DACL_SECURITY_INFORMATION)
	if err != nil {
		t.Fatal(err)
	}
	dacl, _, err := sd.DACL()
	if err != nil || dacl == nil || dacl.AceCount != 1 {
		t.Fatalf("DACL = %s (%v)", sd.String(), err)
	}
	// Test süreci SYSTEM değil: bağlanamamalı.
	if c, err := Dial(l.Name(), nil); err == nil {
		c.Close()
		t.Fatal("SYSTEM olmayan süreç bağlandı")
	}
}

func TestShadeNames(t *testing.T) {
	s, h := RandomShadeName(), RandomName()
	if !IsShadeName(s) || IsShadeName(h) || !IsSessionName(h) || IsSessionName(s) || len(s) != len(shadePrefix)+32 {
		t.Fatalf("adlar: %s %s", s, h)
	}
}
