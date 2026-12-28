#!/bin/sh
# Bütün Go ve Flutter testlerini koşar. Yavaş olan süre motoru birbirinden bağımsız parçalara bölünür ve
# aynı anda çalışır; parçalar testlerin tamamını kapsar.
set -u
cd "$(dirname "$0")/.."
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
go vet ./... || exit 1
bad=$(gofmt -l cmd contract internal)
[ -z "$bad" ] || { echo "gofmt: $bad" >&2; exit 1; }
go test -c -o "$out/balance.test.exe" ./internal/balance || exit 1
part() { # ad, seçenekler
	name=$1
	shift
	(cd internal/balance && "$out/balance.test.exe" -test.count=1 "$@") >"$out/$name.txt" 2>&1 || echo "$name" >>"$out/failed"
}
random='^TestRandomCombinations$'
for n in '[01]' '[23]' '[45]' '[67]' '[89]' '1[01]'; do
	part "random $n" -test.run "$random/^$n\$" &
done
part a -test.run '^Test[A-C]' &
part d -test.run '^Test[D-G]' &
part h -test.run '^Test[H-O]' &
part p -test.run '^Test([PQ]|R([^a]|a[^n]))' &
part s -test.run '^TestS' &
part other -test.skip "^Test[A-S]" &
go test -count=1 $(go list ./... | grep -v '/internal/balance$') >"$out/rest.txt" 2>&1 || echo rest >>"$out/failed" &
for p in packages/*/; do
	(cd "$p" && flutter pub get && dart analyze --fatal-infos && if [ -d test ]; then flutter test --no-pub; fi) >"$out/$(basename "$p").txt" 2>&1 || basename "$p" >>"$out/failed" &
done
wait
if [ -f "$out/failed" ]; then
	while read -r n; do
		echo "== $n"
		cat "$out/$n.txt"
	done <"$out/failed"
	exit 1
fi
grep -v 'no test files' "$out/rest.txt"
echo "ok   süre motoru (12 parça)"
echo "ok   paketler"
