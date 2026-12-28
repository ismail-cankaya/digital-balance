#!/bin/sh
# Yayın dosyalarını dist/ içine derler: digitalbalance.exe, SHA256SUMS.
# Aynı kaynak ve aynı Go sürümü her bilgisayarda aynı dosyayı verir.
set -eu
cd "$(dirname "$0")/.."
version=$(cat VERSION)
for p in packages/*/pubspec.yaml; do
	grep -qx "version: $version" "$p" || { echo "$p sürümü $version değil" >&2; exit 1; }
done
want=$(sed -n 's/^go //p' go.mod)
export GOTOOLCHAIN="go$want"
rm -f dist/digitalbalance.exe dist/SHA256SUMS
mkdir -p dist
GOFLAGS= GOEXPERIMENT= GOOS=windows GOARCH=amd64 GOAMD64=v1 CGO_ENABLED=0 \
	go build -trimpath -buildvcs=false -ldflags "-s -w -buildid= -X main.version=$version" -o dist/digitalbalance.exe ./cmd/digitalbalance
(cd dist && sha256sum digitalbalance.exe | tee SHA256SUMS)
