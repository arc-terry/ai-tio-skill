#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
guard="$repo_dir/scripts/tio-agent-guard"
tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/tio-agent-tests.XXXXXX")
trap 'rm -rf -- "$tmp_dir"' EXIT

passed=0
failed=0

pass() { printf 'ok - %s\n' "$1"; passed=$((passed + 1)); }
fail() { printf 'not ok - %s\n' "$1" >&2; failed=$((failed + 1)); }
expect_success() {
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then pass "$name"; else fail "$name"; fi
}
expect_failure() {
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then fail "$name"; else pass "$name"; fi
}

log="$tmp_dir/human.log"
printf 'old\nnew\n' > "$log"
marker="$tmp_dir/fake-tio-marker"
TIO_FAKE_MARKER="$marker" expect_success 'read-only reads a regular log' \
  "$guard" read --log "$log" --lines 1
[[ ! -e $marker ]] && pass 'read-only never invokes Tio' || fail 'read-only never invokes Tio'

ln -s "$log" "$tmp_dir/log-link"
expect_failure 'read-only rejects a log symlink' \
  "$guard" read --log "$tmp_dir/log-link"
expect_failure 'read-only rejects an implicit port argument' \
  "$guard" read --log "$log" --port "$tmp_dir/tty"

payload="$tmp_dir/payload.txt"
printf 'status?\r\n' > "$payload"
binary_payload="$tmp_dir/binary.txt"
printf 'bad\001' > "$binary_payload"
device_root="$tmp_dir/devices"
mkdir -p "$device_root"
fake_port="$device_root/ttyFAKE"
: > "$fake_port"
state_dir="$tmp_dir/state"
audit_dir="$tmp_dir/audit"

base_write=("$guard" write --enable-read-write --port "$fake_port" --baud 115200 \
  --data-bits 8 --parity none --stop-bits 1 --flow-control none --human-tio-stopped \
  --session-seconds 5 --read-bytes 128 --state-dir "$state_dir" --audit-dir "$audit_dir" \
  --payload-file "$payload")

expect_failure 'read-write requires every UART option' \
  "$guard" write --enable-read-write --port "$fake_port" --baud 115200
expect_failure 'read-write requires stopped-human-Tio attestation' \
  "$guard" write --enable-read-write --port "$fake_port" --baud 115200 \
  --data-bits 8 --parity none --stop-bits 1 --flow-control none \
  --session-seconds 5 --read-bytes 128 --state-dir "$state_dir" --audit-dir "$audit_dir" \
  --chat-confirmation-ref CHAT-ATTEST-001 --payload-file "$payload"
expect_failure 'production mode rejects a non-device port' \
  "${base_write[@]}" --chat-confirmation-ref CHAT-PRODUCTION-001
expect_failure 'read-write rejects binary data' \
  "$guard" write --enable-read-write --port "$fake_port" --baud 115200 \
  --data-bits 8 --parity none --stop-bits 1 --flow-control none --human-tio-stopped \
  --session-seconds 5 --read-bytes 128 --state-dir "$state_dir" --audit-dir "$audit_dir" \
  --chat-confirmation-ref CHAT-BINARY-001 --payload-file "$binary_payload"
expect_failure 'raw pass-through flags are rejected' \
  "${base_write[@]}" --chat-confirmation-ref CHAT-RAW-001 --raw

export TIO_AGENT_TESTING=1
export TIO_AGENT_TEST_DEVICE_ROOT="$device_root"
export TIO_AGENT_TIO_BIN="$repo_dir/tests/fake-tio.sh"
export TIO_FAKE_MARKER="$marker"
expect_success 'valid text-only write runs fake Tio once' \
  "${base_write[@]}" --chat-confirmation-ref CHAT-WRITE-001
[[ $(wc -l < "$marker") -eq 1 ]] && pass 'fake Tio was invoked for write mode' || fail 'fake Tio was invoked for write mode'

expect_failure 'confirmation reference cannot be reused' \
  "${base_write[@]}" --chat-confirmation-ref CHAT-WRITE-001
expect_failure 'control-line flags are rejected' \
  "${base_write[@]}" --chat-confirmation-ref CHAT-DTR-001 --dtr

mkdir -p "$state_dir/active.lock"
expect_failure 'concurrent guarded session is rejected' \
  "${base_write[@]}" --chat-confirmation-ref CHAT-LOCK-001
rmdir "$state_dir/active.lock"

audit_file=$(find "$audit_dir" -type f -name '*.audit' | head -n 1)
[[ -n $audit_file ]] && pass 'write creates an audit record' || fail 'write creates an audit record'
if [[ -n $audit_file ]] && grep -Fq 'payload_sha256=' "$audit_file" && ! grep -Fq 'status?' "$audit_file"; then
  pass 'audit records metadata without payload text'
else
  fail 'audit records metadata without payload text'
fi

unset TIO_AGENT_TESTING TIO_AGENT_TEST_DEVICE_ROOT TIO_AGENT_TIO_BIN TIO_FAKE_MARKER

printf '%s passed; %s failed\n' "$passed" "$failed"
((failed == 0))

"$repo_dir/tests/test_operator_interactive.sh"
