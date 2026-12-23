#!/usr/bin/env bash
# Native release-candidate build and synthetic smoke checks. No publication.
set -euo pipefail
cd "$(dirname "$0")/.."
version=${1:-v0.1.0-alpha.1}
[[ $version =~ ^v[0-9]+\.[0-9]+\.[0-9]+-alpha\.[0-9]+$ ]] || { echo 'Expected an alpha version' >&2; exit 2; }
arch=$(go env GOARCH)
[[ $(go env GOOS) == linux && ( $arch == amd64 || $arch == arm64 ) ]] || { echo 'Native Linux amd64 or arm64 only' >&2; exit 2; }
# Cross compilation alone cannot qualify an architecture.
case "$(uname -m):$arch" in x86_64:amd64|aarch64:arm64) ;; *) echo 'Native runner required' >&2; exit 2 ;; esac
mkdir -p dist
work=$(mktemp -d)
server_pid=
cleanup() {
    if [[ -n $server_pid ]]; then kill "$server_pid" 2>/dev/null || true; wait "$server_pid" 2>/dev/null || true; fi
    rm -rf -- "$work"
}
trap cleanup EXIT
name="housekeeparr-${version}-linux-${arch}"
export GOTOOLCHAIN=local
CGO_ENABLED=0 go build -mod=readonly -trimpath -ldflags "-s -w -X main.version=$version" -o "$work/housekeeparr" ./cmd/housekeeparr
[[ $("$work/housekeeparr" version) == "$version" ]]
"$work/housekeeparr" help
# Confirm the executable is a static Linux binary, not an accidentally
# dependent executable. readelf reads headers without executing the file.
readelf -l "$work/housekeeparr" > "$work/elf.txt"
if grep -q 'INTERP' "$work/elf.txt"; then echo 'Unexpected dynamic interpreter' >&2; exit 1; fi
cat > "$work/smoke.toml" <<'TOML'
version = 1
[[sonarr]]
id = "sonarr"
url = "http://127.0.0.1:8989"
api_key = "env:HK_SMOKE_KEY"
download_clients = { "qBittorrent" = "qbit" }
[[qbittorrent]]
id = "qbit"
url = "http://127.0.0.1:8080"
username = "example"
password = "env:HK_SMOKE_PASSWORD"
TOML
HK_SMOKE_KEY=synthetic HK_SMOKE_PASSWORD=synthetic "$work/housekeeparr" config validate --config "$work/smoke.toml"
# Demo only: never connect to configured services or reuse existing state.
port=${HK_SMOKE_PORT:-18485}
"$work/housekeeparr" demo --listen "127.0.0.1:$port" >"$work/demo.log" 2>&1 &
server_pid=$!
ready=false
for _ in $(seq 1 40); do
    kill -0 "$server_pid" 2>/dev/null || break
    if curl --noproxy '*' --max-time 2 -fsS "http://127.0.0.1:$port/" >"$work/demo.html" 2>/dev/null; then ready=true; break; fi
    sleep 1
done
cat "$work/demo.log"
[[ $ready == true ]] && grep -qi 'Housekeeparr' "$work/demo.html" || { echo 'Demo smoke test failed' >&2; exit 1; }
kill "$server_pid"
wait "$server_pid"
server_pid=
# Bundle only the expected public files; no build logs or local config/state.
cp LICENSE housekeeparr.example.toml "$work/"
tar -C "$work" -czf "dist/$name.tar.gz" housekeeparr LICENSE housekeeparr.example.toml
(cd dist && sha256sum "$name.tar.gz" > "$name.tar.gz.sha256" && sha256sum -c "$name.tar.gz.sha256")
tar -tzf "dist/$name.tar.gz"
