// Package authz, parola denetiminin sonuçlarıdır. Parolayı motor bilmez ve saklamaz: köprünün
// öteki ucundaki program doğrular, motor yalnız sonucu öğrenir (contract/README.md).
package authz

import (
	"errors"
	"fmt"
	"time"
)

const (
	// MaxPasswordAttempts, kilide kadar yapılabilecek yanlış denemedir.
	MaxPasswordAttempts = 5
	// LockoutDuration, çok fazla yanlış denemeden sonraki bekleme süresidir.
	LockoutDuration = 5 * time.Minute
)

var (
	// ErrAdminRequired: iş yönetici yetkisi ister.
	ErrAdminRequired = errors.New("authz: Yönetici Modu gerekli")
	// ErrUnavailable: parolayı doğrulayacak program bağlı değil.
	ErrUnavailable = errors.New("authz: parola şu an doğrulanamıyor")
	// ErrNotAdmin: parola doğru ama hesap uygun değil.
	ErrNotAdmin = errors.New("authz: hesap uygun değil")
	// ErrBlank: Windows hesabının parolası yok; parola yerine geçemez.
	ErrBlank = errors.New("authz: hesabın parolası yok")
)

// BadPasswordError: parola yanlış; Remaining kilide kadar kalan deneme.
type BadPasswordError struct{ Remaining int }

func (e *BadPasswordError) Error() string {
	return fmt.Sprintf("authz: parola yanlış (kalan deneme %d)", e.Remaining)
}

// LockedOutError: çok fazla yanlış deneme; RetryAfter sonra yeniden denenebilir.
type LockedOutError struct{ RetryAfter time.Duration }

func (e *LockedOutError) Error() string {
	return fmt.Sprintf("authz: kilitli (%s sonra)", e.RetryAfter)
}
