#!/usr/bin/env bash
# Usage: verify.sh <project-dir> [bearer-token]
# Exit 0: all passed. 1: something failed. 2: nothing failed but something did not run.
set -uo pipefail
cd "${1:?usage: $0 <project-dir> [bearer-token]}" || exit 66
token=${2:-} port=${PORT:-5080} failed=0 skipped=0 pid=""
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
trap '[ -n "$pid" ] && kill "$pid" 2>/dev/null' EXIT
summary=()
pass() { summary+=("PASS     $1"); }
fail() { summary+=("FAIL     $1"); failed=1; }
skip() { summary+=("NOT RUN  $1: $2"); skipped=1; }
step() { local label=$1; shift; echo "== $label"; if "$@"; then pass "$label"; else fail "$label"; fi; }

api=$(find src -maxdepth 2 -name '*.Api.csproj' | head -1)
[ -n "$api" ] || { echo "No src/*.Api project found" >&2; exit 66; }

if command -v npx >/dev/null; then
  step "spec lint" npx -y @stoplight/spectral-cli@6 lint api/openapi.yaml -r .spectral.yaml
else skip "spec lint" "Node.js not installed"; fi

step "build (API)" dotnet build "$api" -c Release
step "tests" dotnet test -c Release

if ! command -v schemathesis >/dev/null; then
  skip "contract tests" "install with: pip install schemathesis"
elif curl -s -o /dev/null "http://127.0.0.1:$port"; then
  skip "contract tests" "port $port is already in use; set PORT"
else
  dir=$(dirname "$api"); name=$(basename "$api" .csproj)
  (cd "$dir" && ASPNETCORE_ENVIRONMENT=Development exec dotnet "bin/Release/net10.0/$name.dll" --urls "http://127.0.0.1:$port") >/dev/null 2>&1 &
  pid=$!
  up=0; for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$port" && { up=1; break; }; sleep 0.2; done
  if [ $up = 1 ]; then
    auth=(); [ -n "$token" ] && auth=(-H "Authorization: Bearer $token")
    step "contract tests" schemathesis run api/openapi.yaml --url "http://127.0.0.1:$port" "${auth[@]}"
  else fail "contract tests (API did not start)"; fi
fi

echo; printf '%s\n' "${summary[@]}"
[ $failed = 1 ] && exit 1; [ $skipped = 1 ] && exit 2; exit 0
