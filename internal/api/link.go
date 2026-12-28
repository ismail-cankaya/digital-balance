package api

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"sync"

	"digitalbalance/contract"
)

var errClosed = errors.New("köprü bağlantısı kapandı")

// link bir köprü bağlantısıdır; motorun isteklerini de taşır.
type link struct {
	c    io.ReadWriteCloser
	done chan struct{}
	once sync.Once
	wake chan struct{} // sırada olay var

	write sync.Mutex

	mu      sync.Mutex
	last    int64
	waiting map[int64]chan contract.Message
}

func newLink(c io.ReadWriteCloser) *link {
	return &link{c: c, done: make(chan struct{}), wake: make(chan struct{}, 1), waiting: map[int64]chan contract.Message{}}
}

func (l *link) close() { l.once.Do(func() { close(l.done); l.c.Close() }) }

func (l *link) poke() {
	select {
	case l.wake <- struct{}{}:
	default:
	}
}

func (l *link) send(m contract.Message) {
	b, err := json.Marshal(m)
	if err != nil {
		return
	}
	l.write.Lock()
	defer l.write.Unlock()
	if _, err := l.c.Write(append(b, '\n')); err != nil {
		l.close()
	}
}

// call köprüye istek yollar ve yanıtını bekler.
func (l *link) call(ctx context.Context, method string, params any) (json.RawMessage, error) {
	raw, err := json.Marshal(params)
	if err != nil {
		return nil, err
	}
	ch := make(chan contract.Message, 1)
	l.mu.Lock()
	l.last++
	id := l.last
	l.waiting[id] = ch
	l.mu.Unlock()
	defer func() { l.mu.Lock(); delete(l.waiting, id); l.mu.Unlock() }()
	l.send(contract.Message{V: contract.Version, ID: id, Method: method, Params: raw})
	select {
	case m := <-ch:
		if m.Error != nil {
			return nil, m.Error
		}
		return m.Result, nil
	case <-l.done:
		return nil, errClosed
	case <-ctx.Done():
		return nil, ctx.Err()
	}
}

// answer köprünün yanıtını bekleyene verir.
func (l *link) answer(m contract.Message) {
	l.mu.Lock()
	ch := l.waiting[m.ID]
	delete(l.waiting, m.ID)
	l.mu.Unlock()
	if ch != nil {
		ch <- m
	}
}
