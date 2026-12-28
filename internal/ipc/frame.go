// Package ipc, servis ile oturum yardımcısı arasındaki yerel named pipe
// kanalıdır; dışarıya açık sözleşme değildir.
package ipc

import (
	"encoding/binary"
	"errors"
	"io"

	"digitalbalance/internal/protocol"
)

// MaxFrame, bir çerçevenin en büyük yük boyutudur.
const MaxFrame = protocol.MaxMessageBytes

var ErrFrameTooLarge = errors.New("ipc: çerçeve çok büyük")

func writeFrame(w io.Writer, payload []byte) error {
	if len(payload) > MaxFrame {
		return ErrFrameTooLarge
	}
	buf := make([]byte, 4+len(payload))
	binary.LittleEndian.PutUint32(buf, uint32(len(payload)))
	copy(buf[4:], payload)
	_, err := w.Write(buf)
	return err
}

func readFrame(r io.Reader) ([]byte, error) {
	var hdr [4]byte
	if _, err := io.ReadFull(r, hdr[:]); err != nil {
		return nil, err
	}
	n := binary.LittleEndian.Uint32(hdr[:])
	if n > MaxFrame {
		return nil, ErrFrameTooLarge
	}
	buf := make([]byte, n)
	if _, err := io.ReadFull(r, buf); err != nil {
		return nil, err
	}
	return buf, nil
}
