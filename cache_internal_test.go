package traefikgeoip2

import (
	"os"
	"testing"
	"time"
)

func TestLoadDBSharesOneCopy(t *testing.T) {
	data, err := os.ReadFile("GeoLite2-Country.mmdb")
	if err != nil {
		t.Fatalf("read test DB: %v", err)
	}
	path := t.TempDir() + "/GeoLite2-Country.mmdb"
	if err := os.WriteFile(path, data, 0o600); err != nil {
		t.Fatalf("write test DB: %v", err)
	}
	key := dbTypeCountry + ":" + path

	cached := func() *cachedDB {
		t.Helper()
		if _, _, err := loadDB(path, ""); err != nil {
			t.Fatalf("loadDB: %v", err)
		}
		dbCacheMu.Lock()
		defer dbCacheMu.Unlock()
		return dbCache[key]
	}

	first := cached()
	if first == nil {
		t.Fatal("loadDB didn't cache the DB")
	}
	if again := cached(); again != first {
		t.Error("a second load of an unchanged file read it again")
	}

	later := time.Now().Add(time.Minute)
	if err := os.Chtimes(path, later, later); err != nil {
		t.Fatalf("chtimes: %v", err)
	}
	if changed := cached(); changed == first {
		t.Error("a load after the file changed reused the old copy")
	}

	ResetLookup()
	dbCacheMu.Lock()
	n := len(dbCache)
	dbCacheMu.Unlock()
	if n != 0 {
		t.Errorf("ResetLookup left %d cached DBs", n)
	}
}
