package balance

import (
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"slices"
	"strings"

	"digitalbalance/contract"
)

// Uzaktan kontrol 6.4 ve öncesinin kendi veritabanında tuttuğu dijital denge verisi motora bir kez
// taşınır. Tablolar ve sütunlar aynıdır; ebeveyn parolası ve onay anahtarları orada kalır.

var (
	// ErrImported: veri daha önce taşındı ya da motor kullanılmaya başladı.
	ErrImported = errors.New("balance: veri daha önce taşınmış")
	// ErrImport: gelen veri tanınmıyor.
	ErrImport = errors.New("balance: taşınan veri geçersiz")
)

// importTables taşınabilen tablolardır.
var importTables = []string{"balance_accounts", "balance_rules", "balance_usage", "balance_apps", "balance_asks", "balance_exempt",
	"balance_holidays", "balance_alive", "balance_off", "balance_known", "balance_gate", "balance_known_apps", "balance_app_asks",
	"balance_categories", "balance_extra", "balance_tasks"}

// Imported: eski veri alındı ya da alınacak veri yoktu.
func (e *Engine) Imported() (bool, error) {
	var n int
	err := e.s.db.QueryRow(`SELECT COUNT(*) FROM balance_imported`).Scan(&n)
	return n > 0, err
}

// Import eski veriyi tek işlemde yazar ve yükler. Yalnız Run'dan önce ve bir kez yapılabilir; hata
// olursa hiçbir şey yazılmaz.
func (e *Engine) Import(in contract.Import) error {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.started {
		return ErrImported
	}
	if err := e.s.importAll(in, e.o.Now().UnixMilli()); err != nil {
		return err
	}
	return e.load()
}

func (s store) importAll(in contract.Import, at int64) error {
	for name := range in.Tables {
		if !slices.Contains(importTables, name) {
			return fmt.Errorf("%w: tablo %.40q", ErrImport, name)
		}
	}
	tx, err := s.db.Begin()
	if err != nil {
		return err
	}
	defer tx.Rollback()
	var n int
	if err := tx.QueryRow(`SELECT (SELECT COUNT(*) FROM balance_imported) + (SELECT COUNT(*) FROM balance_accounts)`).Scan(&n); err != nil {
		return err
	} else if n > 0 {
		return ErrImported
	}
	for _, name := range importTables {
		if err := importTable(tx, name, in.Tables[name]); err != nil {
			return err
		}
	}
	for name, seq := range in.Sequences {
		if !slices.Contains(importTables, name) {
			return fmt.Errorf("%w: sayaç %.40q", ErrImport, name)
		}
		// Numara geri gitmez; yalnız sayacı olan tablolarda satır vardır.
		if _, err := tx.Exec(`DELETE FROM sqlite_sequence WHERE name = ?1 AND seq < ?2`, name, seq); err != nil {
			return err
		}
		if _, err := tx.Exec(`INSERT INTO sqlite_sequence (name, seq) SELECT ?1, ?2 WHERE NOT EXISTS (SELECT 1 FROM sqlite_sequence WHERE name = ?1)`, name, seq); err != nil {
			return err
		}
	}
	if _, err := tx.Exec(`INSERT INTO balance_imported (id, at) VALUES (1, ?)`, at); err != nil {
		return err
	}
	return tx.Commit()
}

func importTable(tx *sql.Tx, name string, t contract.Table) error {
	if len(t.Rows) == 0 {
		return nil
	}
	var known []string
	rows, err := tx.Query(`SELECT name FROM pragma_table_info(?)`, name)
	if err != nil {
		return err
	}
	for rows.Next() {
		var c string
		if err := rows.Scan(&c); err != nil {
			rows.Close()
			return err
		}
		known = append(known, c)
	}
	if err := errors.Join(rows.Err(), rows.Close()); err != nil {
		return err
	}
	for i, c := range t.Columns { // ad SQL'e yazılır: yalnız bizim sütunlarımız
		if !slices.Contains(known, c) || slices.Contains(t.Columns[:i], c) {
			return fmt.Errorf("%w: %s sütunu %.40q", ErrImport, name, c)
		}
	}
	if len(t.Columns) == 0 {
		return fmt.Errorf("%w: %s sütunsuz", ErrImport, name)
	}
	add, err := tx.Prepare(`INSERT INTO ` + name + ` (` + strings.Join(t.Columns, ", ") + `) VALUES (?` + strings.Repeat(", ?", len(t.Columns)-1) + `)`)
	if err != nil {
		return err
	}
	defer add.Close()
	for _, r := range t.Rows {
		if len(r) != len(t.Columns) {
			return fmt.Errorf("%w: %s satırı eksik", ErrImport, name)
		}
		v := make([]any, len(r))
		for i, x := range r {
			switch x := x.(type) {
			case string:
				v[i] = x
			case json.Number:
				n, err := x.Int64()
				if err != nil {
					return fmt.Errorf("%w: %s sayısı", ErrImport, name)
				}
				v[i] = n
			default:
				return fmt.Errorf("%w: %s değeri", ErrImport, name)
			}
		}
		if _, err := add.Exec(v...); err != nil {
			return fmt.Errorf("%w: %s: %w", ErrImport, name, err)
		}
	}
	return nil
}
