package balance

import (
	"bytes"
	"encoding/json"
	"errors"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
	"time"

	"digitalbalance/contract"
	"digitalbalance/internal/db"
)

// oldData, 6.4'ün veritabanındaki her tablodan satır içerir.
const oldData = `{"tables": {
	"balance_accounts": {"columns": ["sid","name","zone","day","shared","child","kid","age","profile","paused","gate","homework","homework_skip","breaks"], "rows": [
		["S-1-5-21-1-1001","PC\\cocuk","TR","2027-01-10",0,0,0,"","child:1",0,"open","","",""],
		["S-1-5-21-1-1002","PC\\anne","TR","2027-01-10",1,0,0,"","",0,"open","","",""],
		["child:1","Ayşe","TR","2027-01-10",0,0,1,"","",0,"allow","[{\"days\":31,\"from\":960,\"to\":1080}]","2027-01-10",""]]},
	"balance_rules": {"columns": ["id","sid","app","minutes","action","skip_day","app_name","app_keys","extra_day","extra_ms","hours","until_ms","off_days","day_minutes"], "rows": [
		[3,"child:1","",90,"dim","","","","2027-01-10",900000,"",0,0,"[60,60,60,60,60,120,120]"],
		[7,"child:1","oyun.exe",30,"warn","","Oyun","[\"oyun.exe\"]","",0,"",0,64,""],
		[8,"child:1","@hours",0,"dim","","","","",0,"[{\"days\":127,\"from\":540,\"to\":1260}]",0,0,""]]},
	"balance_usage": {"columns": ["sid","day","app","ms"], "rows": [
		["child:1","2027-01-09","",3600000],["child:1","2027-01-10","",1800000],["child:1","2027-01-10","oyun.exe",600000]]},
	"balance_apps": {"columns": ["app","name","keys"], "rows": [["oyun.exe","Oyun","[\"oyun.exe\"]"]]},
	"balance_asks": {"columns": ["id","sid","rule","day","at","state","minutes"], "rows": [[4,"child:1",7,"2027-01-10",1799571600000,"wait",0]]},
	"balance_exempt": {"columns": ["sid","app","name","keys"], "rows": [["child:1","ders.exe","Ders","[\"ders.exe\"]"]]},
	"balance_holidays": {"columns": ["first","last"], "rows": [["2027-01-22","2027-02-05"]]},
	"balance_alive": {"columns": ["id","wall","up","awake"], "rows": [[1,1799571600000,3600000,3600000]]},
	"balance_off": {"columns": ["at","ms"], "rows": [[1799485200000,60000]]},
	"balance_known": {"columns": ["sid"], "rows": [["S-1-5-21-1-1001"],["S-1-5-21-1-1002"]]},
	"balance_gate": {"columns": ["sid","app","name","keys","rule"], "rows": [["child:1","oyun.exe","Oyun","[\"oyun.exe\"]","allow"]]},
	"balance_known_apps": {"columns": ["sid","app"], "rows": [["child:1","oyun.exe"]]},
	"balance_app_asks": {"columns": ["id","sid","app","name","keys","at"], "rows": [[1000000005,"child:1","yeni.exe","Yeni","[\"yeni.exe\"]",1799571600000]]},
	"balance_categories": {"columns": ["app","name","keys","category"], "rows": [["oyun.exe","Oyun","[\"oyun.exe\"]","game"]]},
	"balance_extra": {"columns": ["sid","day","app","ms"], "rows": [["child:1","2027-01-10","",900000]]},
	"balance_tasks": {"columns": ["id","sid","name","minutes","daily","app","state","day"], "rows": [[2000000009,"child:1","Oda",15,1,"","",""]]}
}, "sequences": {"balance_rules": 12, "balance_asks": 9, "balance_app_asks": 1000000005, "balance_tasks": 2000000009}}`

func oldImport(t *testing.T) (in contract.Import) {
	t.Helper()
	d := json.NewDecoder(strings.NewReader(oldData))
	d.UseNumber()
	if err := d.Decode(&in); err != nil {
		t.Fatal(err)
	}
	if len(in.Tables) != len(importTables) {
		t.Fatalf("örnek veri %d tablo, taşınan %d", len(in.Tables), len(importTables))
	}
	return in
}

// fresh, yeni kurulmuş ve daha çalışmamış motordur.
func fresh(t *testing.T) *rig {
	t.Helper()
	d, err := db.Open(filepath.Join(t.TempDir(), "data.db"))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { d.Close() })
	r := &rig{t: t, db: d, wall: time.Date(2027, 1, 10, 9, 0, 0, 0, time.UTC), up: time.Hour, awake: time.Hour, zone: "TR",
		sessions: []Session{{ID: 1, SID: kid, Name: `PC\cocuk`}}, helper: true, lockWorks: true}
	r.open()
	return r
}

// table tablonun satırlarını JSON olarak verir; in ile aynı sütun sırası.
func (r *rig) table(name string, columns []string) string {
	r.t.Helper()
	rows, err := r.db.Query(`SELECT ` + strings.Join(columns, ", ") + ` FROM ` + name + ` ORDER BY 1, 2`)
	if len(columns) == 1 {
		rows, err = r.db.Query(`SELECT ` + columns[0] + ` FROM ` + name + ` ORDER BY 1`)
	}
	if err != nil {
		r.t.Fatal(err)
	}
	defer rows.Close()
	out := [][]any{}
	for rows.Next() {
		v, p := make([]any, len(columns)), make([]any, len(columns))
		for i := range v {
			p[i] = &v[i]
		}
		if err := rows.Scan(p...); err != nil {
			r.t.Fatal(err)
		}
		out = append(out, v)
	}
	b, err := json.Marshal(out)
	if err != nil || rows.Err() != nil {
		r.t.Fatal(err, rows.Err())
	}
	return string(b)
}

func (r *rig) stored() (n int) {
	r.t.Helper()
	for _, name := range append([]string{"balance_imported"}, importTables...) {
		var c int
		if err := r.db.QueryRow(`SELECT COUNT(*) FROM ` + name).Scan(&c); err != nil {
			r.t.Fatal(err)
		}
		n += c
	}
	return n
}

func TestImportKeepsEverything(t *testing.T) {
	r, in := fresh(t), oldImport(t)
	if done, err := r.Imported(); done || err != nil {
		t.Fatal(done, err)
	}
	if err := r.Import(in); err != nil {
		t.Fatal(err)
	}
	for name, tab := range in.Tables {
		var want, got any
		b, _ := json.Marshal(tab.Rows)
		_ = json.Unmarshal(b, &want)
		_ = json.Unmarshal([]byte(r.table(name, tab.Columns)), &got)
		if !reflect.DeepEqual(want, got) {
			t.Errorf("%s\n  eski %v\n  yeni %v", name, want, got)
		}
	}
	for name, want := range in.Sequences {
		var seq int64
		if err := r.db.QueryRow(`SELECT seq FROM sqlite_sequence WHERE name = ?`, name).Scan(&seq); err != nil || seq != want {
			t.Errorf("%s sayacı %d, beklenen %d (%v)", name, seq, want, err)
		}
	}
	if done, err := r.Imported(); !done || err != nil {
		t.Error(done, err)
	}
	check := func(when string) {
		t.Helper()
		st := r.of("child:1")
		if st.Name != "Ayşe" || len(st.Rules) != 2 || st.Hours == nil || st.Used < 30*time.Minute || st.Gate != GateAllow {
			t.Errorf("%s: %+v", when, st)
		}
		if !r.Shared("S-1-5-21-1-1002") {
			t.Errorf("%s: ortak hesap kayboldu", when)
		}
	}
	check("taşınınca")
	r.run(tickEvery) // motor taşınan veriyle çalışır
	check("çalışınca")
	r.open()
	check("yeniden açılınca")
}

func TestImportOnce(t *testing.T) {
	r, in := fresh(t), oldImport(t)
	if err := r.Import(in); err != nil {
		t.Fatal(err)
	}
	n := r.stored()
	if err := r.Import(in); !errors.Is(err, ErrImported) || r.stored() != n {
		t.Errorf("ikinci alma: %v, satır %d → %d", err, n, r.stored())
	}
	r = fresh(t)
	if err := r.Import(contract.Import{}); err != nil { // taşınacak bir şey yoktu
		t.Fatal(err)
	}
	if err := r.Import(in); !errors.Is(err, ErrImported) {
		t.Errorf("boş almadan sonra: %v", err)
	}
}

// Bozuk veride hiçbir şey yazılmaz ve doğrusu sonra alınabilir.
func TestImportAllOrNothing(t *testing.T) {
	for name, spoil := range map[string]func(*contract.Import){
		"bilinmeyen tablo": func(in *contract.Import) { in.Tables["balance_parent"] = contract.Table{} },
		"bilinmeyen sütun": func(in *contract.Import) {
			in.Tables["balance_tasks"].Columns[1] = "sid) SELECT 1; --"
		},
		"yinelenen sütun": func(in *contract.Import) { in.Tables["balance_tasks"].Columns[1] = "id" },
		"eksik satır": func(in *contract.Import) {
			in.Tables["balance_tasks"].Rows[0] = in.Tables["balance_tasks"].Rows[0][:3]
		},
		"boş değer": func(in *contract.Import) { in.Tables["balance_tasks"].Rows[0][2] = nil },
		"kesirli sayı": func(in *contract.Import) {
			in.Tables["balance_tasks"].Rows[0][3] = json.Number("1.5")
		},
		"yinelenen kayıt": func(in *contract.Import) {
			tab := in.Tables["balance_tasks"]
			tab.Rows = append(tab.Rows, tab.Rows[0])
			in.Tables["balance_tasks"] = tab
		},
		"bilinmeyen sayaç": func(in *contract.Import) { in.Sequences["audit"] = 5 },
	} {
		t.Run(name, func(t *testing.T) {
			r, in := fresh(t), oldImport(t)
			spoil(&in)
			if err := r.Import(in); !errors.Is(err, ErrImport) {
				t.Errorf("hata %v", err)
			}
			if n := r.stored(); n != 0 {
				t.Errorf("%d satır yazıldı", n)
			}
			if err := r.Import(oldImport(t)); err != nil {
				t.Errorf("doğrusu alınamadı: %v", err)
			}
		})
	}
}

// Türkçe harfler ve kaçışlar bozulmaz.
func TestImportText(t *testing.T) {
	r, in := fresh(t), oldImport(t)
	const name = "Şükrü \"İğne\" \\ 🎮\n"
	in.Tables["balance_tasks"].Rows[0][2] = name
	if err := r.Import(in); err != nil {
		t.Fatal(err)
	}
	var got []byte
	if err := r.db.QueryRow(`SELECT name FROM balance_tasks`).Scan(&got); err != nil || !bytes.Equal(got, []byte(name)) {
		t.Errorf("%q %v", got, err)
	}
}
