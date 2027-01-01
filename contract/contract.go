// Package contract, uzaktan kontrol köprüsü ile motor arasındaki `balance.*` sözleşmesidir
// (README.md). Zarf, hata kodları ve iki tarafın da sınandığı örnekler buradadır.
package contract

import (
	"embed"
	"encoding/json"
)

const (
	// Version, bu motorun konuştuğu sözleşme sürümüdür; MinVersion desteklediği en eskisi.
	Version    = 1
	MinVersion = 1

	// MaxMessage, tek satırın (mesajın) üst sınırıdır. Taşınan eski veritabanı da tek mesajdır.
	MaxMessage = 64 << 20

	// Pipe, Windows'taki yerel kanaldır; yalnız SYSTEM açabilir.
	Pipe = `\\.\pipe\digital-balance-engine`
)

// Vectors, iki tarafın sınandığı örnekler.
//
//go:embed vectors/*.json
var Vectors embed.FS

// Köprünün kendi metotları; ötekiler README.md'dedir ve kumandanınkilerle aynıdır.
const (
	MethodHello    = "balance.hello"
	MethodImport   = "balance.import"
	MethodHost     = "balance.host"
	MethodAccounts = "balance.accounts"
	MethodDescribe = "balance.describe"
	MethodSync     = "balance.sync"
	MethodShare    = "balance.share"
	MethodPause    = "balance.pause"
	MethodGive     = "balance.give"
	// MethodShutdownLock kapatma şifresini açar ya da kapatır (1.9); parolayı köprü doğrular.
	MethodShutdownLock = "balance.shutdownLock"

	// MethodVerify motorun köprüye tek isteğidir: karartılan ekranda yazılan parola doğru mu.
	MethodVerify = "balance.verify"
)

// FeatureSync: motor MethodSync'i bilir (hello.features).
const FeatureSync = "sync"

// MaxDay, bir günde bildirilebilecek en uzun süredir (saniye): saat değişen gün 25 saattir.
const MaxDay = 25 * 60 * 60

// Olaylar.
const (
	EventChanged = "balance.changed"
	EventLog     = "balance.event"
)

// Hata kodları; adlar uzaktan kontrol protokolününkiyle aynıdır, köprü olduğu gibi iletir.
const (
	CodeInvalid     = "invalid_params"
	CodeUnknown     = "unknown_method"
	CodeForbidden   = "permission_denied"
	CodeUnavailable = "unavailable"
	CodeConflict    = "conflict"
	CodeInternal    = "internal"
	CodeUpdate      = "update_required" // sözleşme sürümleri uyuşmuyor
)

// Error.Data["reason"] değerleri. Öteki nedenler README.md'dedir.
const (
	ReasonAdmin       = "admin_required"
	ReasonProof       = "proof_required"
	ReasonBadPassword = "bad_password" // Data.remainingAttempts
	ReasonLockedOut   = "locked_out"   // Data.retryAfter, saniye
	ReasonBlank       = "blank_password"
	ReasonNotAdmin    = "not_admin"
)

// From, isteği köprüye yapandır. Alanları köprü doldurur; kumandadan geleni kullanmaz.
type From struct {
	// Local: bilgisayarın başındaki uygulama.
	Local bool `json:"local,omitempty"`
	// Admin: isteyenin Yönetici Modu açık.
	Admin bool `json:"admin,omitempty"`
	// Proof: köprü bu işlem için parolayı ya da imzayı doğruladı.
	Proof bool `json:"proof,omitempty"`
	// Bridge: köprünün kendi isteği.
	Bridge bool `json:"bridge,omitempty"`
}

// Error, protokol hatasıdır.
type Error struct {
	Code    string         `json:"code"`
	Message string         `json:"message"`
	Data    map[string]any `json:"data,omitempty"`
}

func (e *Error) Error() string { return e.Code + ": " + e.Message }

// Message, tek satırlık zarftır: istek (Method), yanıt (Result ya da Error) ya da olay (Event).
// İki taraf da istek yollayabilir; ID, isteği yollayanın sayacıdır.
type Message struct {
	V      int             `json:"v"`
	ID     int64           `json:"id,omitempty"`
	Method string          `json:"method,omitempty"`
	From   *From           `json:"from,omitempty"`
	Params json.RawMessage `json:"params,omitempty"`
	Result json.RawMessage `json:"result,omitempty"`
	Error  *Error          `json:"error,omitempty"`
	Event  string          `json:"event,omitempty"`
	Data   json.RawMessage `json:"data,omitempty"`
}

// Host köprünün durumudur (MethodHost).
type Host struct {
	// ParentSet: ebeveyn parolası konmuş. Opener: konmamışken ekranı açan Windows hesabının adı.
	ParentSet bool   `json:"parentSet"`
	Opener    string `json:"opener"`
	// Revision parola her değiştiğinde değişir.
	Revision int64  `json:"revision"`
	Language string `json:"language"` // tr, en
	// Programs, uzaktan kontrolün kurulum klasörleridir: onun pencereleri kapalı uygulama sayılmaz.
	Programs []string `json:"programs"`
}

// Table, taşınan bir tablonun satırlarıdır. Değerler tam sayı ya da metindir.
type Table struct {
	Columns []string `json:"columns"`
	Rows    [][]any  `json:"rows"`
}

// Import, uzaktan kontrolün eski veritabanından taşınandır (MethodImport). Boşsa taşınacak bir şey yoktu.
type Import struct {
	Tables map[string]Table `json:"tables"`
	// Sequences, silinmiş kayıtların numarası yeniden verilmesin diye tabloların son numarasıdır.
	Sequences map[string]int64 `json:"sequences"`
}

// Account, köprünün yetki kararı için bilmesi gerekendir (MethodAccounts).
type Account struct {
	SID     string `json:"sid"`
	Name    string `json:"name"`
	Admin   bool   `json:"admin,omitempty"`   // Windows yöneticisi
	Kid     bool   `json:"kid,omitempty"`     // çocuk profili, Windows hesabı değil
	Limited bool   `json:"limited,omitempty"` // sınırı ya da çocuk profili var
	Shared  bool   `json:"shared,omitempty"`  // ortak hesap
	Current bool   `json:"current,omitempty"` // ekranda ya da süresi işliyor
}

// Use, bir hesabın bir bilgisayarda bir günde geçen süresidir. Peer ve Name yalnız MethodSync
// isteğinde: öbür bilgisayar.
type Use struct {
	SID          string `json:"sid"`
	Peer         string `json:"peer,omitempty"`
	Name         string `json:"name,omitempty"`
	Day          string `json:"day"`
	UsedSeconds  int    `json:"usedSeconds"`
	ExtraSeconds int    `json:"extraSeconds,omitempty"`
}

// Sync, MethodSync isteğidir: bağlı bilgisayarların bütün süreleri. Yanıtı `{accounts: [Use]}`.
type Sync struct {
	Peers []Use `json:"peers"`
}

// Event, köprünün günlüğe yazacağı ve telefonlara bildireceği olaydır (EventLog).
type Event struct {
	Kind    string `json:"kind"`
	Account string `json:"account,omitempty"`
	Kid     string `json:"kid,omitempty"`
	App     string `json:"app,omitempty"`
	Action  string `json:"action,omitempty"`
	JumpMs  int64  `json:"jumpMs,omitempty"`
	Ask     int64  `json:"ask,omitempty"`
	Hours   bool   `json:"hours,omitempty"`
	OffMs   int64  `json:"offMs,omitempty"`
	NewApp  bool   `json:"newApp,omitempty"`
	Task    string `json:"task,omitempty"`
	Again   bool   `json:"again,omitempty"`
}
