# list available receipes
@default:
  just --list

@_prepare:
  tar -xvzf geolite2.tgz

# lint go files
lint:
  golangci-lint run -v

# run regular golang tests
test-go:
  go test -v -cover ./...

@_clean-yaegi:
  rm -rf /tmp/yaegi*

# run tests via yaegi
test-yaegi: && _clean-yaegi
  #!/usr/bin/env bash
  set -euox

  TMP=$(mktemp -d yaegi.XXXXXX -p /tmp)
  WRK="${TMP}/go/src/github.com/traefik-plugins"
  mkdir -p ${WRK}
  ln -s `pwd` "${WRK}"
  cd "${WRK}/$(basename `pwd`)"
  env GOPATH="${TMP}/go" yaegi test -v .

# lint and test
test: _prepare lint test-go test-yaegi

clean:
  rm -rf *.mmdb

# vendor dependencies, then drop geoip2's unsafe string conversion, which yaegi can't load
vendor:
  go mod vendor
  perl -0pi -e 's/\n\t"unsafe"\n/\n/; s/return \*\(\*string\)\(unsafe\.Pointer\(&value\)\)/return string(value)/' vendor/github.com/IncSW/geoip2/common.go
  ! grep -rn '"unsafe"' vendor/

