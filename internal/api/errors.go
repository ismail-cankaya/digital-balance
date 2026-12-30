package api

import (
	"errors"
	"fmt"
	"strings"

	"digitalbalance/contract"
	"digitalbalance/internal/authz"
	"digitalbalance/internal/balance"
)

func newErr(code, msg string) *contract.Error { return &contract.Error{Code: code, Message: msg} }

func withReason(code, msg, reason string) *contract.Error {
	return &contract.Error{Code: code, Message: msg, Data: map[string]any{"reason": reason}}
}

func unavailableReason(msg, reason string) *contract.Error {
	return withReason(contract.CodeUnavailable, msg, reason)
}

func conflictReason(msg, reason string) *contract.Error {
	return withReason(contract.CodeConflict, msg, reason)
}

func errAdmin() *contract.Error {
	return withReason(contract.CodeForbidden, "Yönetici Modu gerekli", contract.ReasonAdmin)
}

// fail sayacın hatalarını protokole eşler.
func (s *Service) fail(method string, err error) *contract.Error {
	switch {
	case errors.Is(err, authz.ErrAdminRequired):
		return errAdmin()
	case errors.Is(err, balance.ErrInvalid) && strings.HasPrefix(method, "balance.child"),
		errors.Is(err, balance.ErrUnknown) && method == "balance.childOn":
		return unavailableReason("Bu hesapta süre yalnız çocuk kullanırken sayılacak şekilde ayarlanmamış", "no_child_mode")
	case errors.Is(err, balance.ErrSharedAction):
		return conflictReason("Ortak hesapta süre dolunca yalnız uyarılır ya da ekran karartılır", "shared_action")
	case errors.Is(err, balance.ErrInvalid) && method == "balance.answer":
		return newErr(contract.CodeInvalid, "minutes 0-1440 olmalı")
	case errors.Is(err, balance.ErrName):
		return conflictReason("Bu adda başka bir çocuk var", "name_taken")
	case errors.Is(err, balance.ErrInvalid) && (method == "balance.kidSave" || method == "balance.adopt"):
		return newErr(contract.CodeInvalid, "name 1-40 karakter, age 2-4, 5-7, 8-12 ya da 13-17 olmalı")
	case errors.Is(err, balance.ErrTooMany) && method == "balance.kidSave":
		return newErr(contract.CodeConflict, "En çok 10 çocuk eklenebilir")
	case errors.Is(err, balance.ErrTooMany) && method == "balance.adopt":
		return newErr(contract.CodeConflict, "En çok 10 kişi, kişi başına 50 sınır ve 20 görev olabilir")
	case errors.Is(err, balance.ErrInvalid) && method == "balance.holidays":
		return newErr(contract.CodeInvalid, "tatiller YYYY-AA-GG, en çok 120 gün olmalı ve çakışmamalı")
	case errors.Is(err, balance.ErrTooMany) && method == "balance.holidays":
		return newErr(contract.CodeConflict, "En çok 20 tatil konabilir")
	case errors.Is(err, balance.ErrInvalid) && (method == "balance.hours" || method == "balance.homework"):
		return newErr(contract.CodeInvalid, "windows 1-20 dilim, days 1-7, from ve to farklı HH:MM olmalı")
	case errors.Is(err, balance.ErrInvalid) && method == "balance.taskSave":
		return newErr(contract.CodeInvalid, "name 1-60 karakter, minutes 5-120 olmalı")
	case errors.Is(err, balance.ErrTooMany) && method == "balance.taskSave":
		return newErr(contract.CodeConflict, "Bir hesaba en çok 20 görev konabilir")
	case errors.Is(err, balance.ErrNoLimit):
		return unavailableReason("Sürenin ekleneceği sınır yok; önce günlük süre koyun", "no_limit")
	case errors.Is(err, balance.ErrInvalid) && method == "balance.breaks":
		return newErr(contract.CodeInvalid, "every 0 ya da 15-240, length 1-60 olmalı; zorunlu mola için every gerekli")
	case errors.Is(err, balance.ErrInvalid) && method == "balance.week":
		return newErr(contract.CodeInvalid, fmt.Sprintf("back 0-%d olmalı", balance.MaxWeeksBack))
	case errors.Is(err, balance.ErrInvalid) && method == "balance.category":
		return newErr(contract.CodeInvalid, "category game, video, chat, study, none ya da boş olmalı")
	case errors.Is(err, balance.ErrTooMany) && method == "balance.category":
		return newErr(contract.CodeConflict, "En çok 500 uygulamanın kategorisi seçilebilir")
	case errors.Is(err, balance.ErrInvalid) && strings.HasPrefix(method, "balance.gate"):
		return newErr(contract.CodeInvalid, "mode open, allow ya da approve, rule allow, block ya da boş olmalı")
	case errors.Is(err, balance.ErrTooMany) && method == "balance.gateApp":
		return newErr(contract.CodeConflict, "Listeye en çok 200 uygulama konabilir")
	case errors.Is(err, balance.ErrWeakApp):
		return unavailableReason("Bu uygulama yalnız dosya adından tanınıyor; istisna yapılamaz", "weak_app")
	case errors.Is(err, balance.ErrAnswered):
		return conflictReason("İstek yanıtlanmış ya da günü geçmiş", "answered")
	case errors.Is(err, balance.ErrTooSoon):
		return conflictReason("Yeniden istemek için birkaç dakika bekleyin", "too_soon")
	case errors.Is(err, balance.ErrInvalid):
		return newErr(contract.CodeInvalid, "minutes 1-1440, action warn, lock, dim ya da sleep olmalı")
	case errors.Is(err, balance.ErrUnknown):
		return newErr(contract.CodeInvalid, "hesap ya da sınır bulunamadı")
	case errors.Is(err, balance.ErrNoApp):
		return unavailableReason("Uygulama bulunamadı; bilgisayarda oturum açıkken yeniden deneyin", "no_app")
	case errors.Is(err, balance.ErrTooMany):
		return newErr(contract.CodeConflict, "Bir hesaba en çok 50 sınır konabilir")
	case errors.Is(err, balance.ErrNoOtherAdmin):
		return unavailableReason("Bilgisayarda sınırsız başka bir yönetici hesabı olmalı", "no_other_admin")
	}
	s.log.Error("süre sınırı işlemi yapılamadı", "method", method, "err", err)
	return newErr(contract.CodeInternal, "Süre sınırı işlemi yapılamadı")
}
