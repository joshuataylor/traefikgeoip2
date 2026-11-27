.PHONY: prepare lint test vendor

export GO111MODULE=on

default: prepare lint test

prepare:
	tar -zxvf geolite2.tgz

lint:
	golangci-lint run

test:
	go test -v -cover ./...

# Drop geoip2's unsafe string conversion after vendoring, because yaegi
# can't load unsafe (same as `just vendor`).
vendor:
	go mod vendor
	perl -0pi -e 's/\n\t"unsafe"\n/\n/; s/return \*\(\*string\)\(unsafe\.Pointer\(&value\)\)/return string(value)/' vendor/github.com/IncSW/geoip2/common.go
	! grep -rn '"unsafe"' vendor/

yaegi:
	yaegi run middleware.go

clean:
	rm -rf ./vendor *.mmdb || exit 0
