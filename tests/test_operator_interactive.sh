#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
launcher="$repo_dir/scripts/tio-herdr-operator-pane"
helper="$repo_dir/scripts/tio-operator-interactive"
tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/tio-operator-tests.XXXXXX")
trap 'rm -rf -- "$tmp_dir"' EXIT
passed=0; failed=0
pass() { printf 'ok - %s\n' "$1"; passed=$((passed + 1)); }
fail() { printf 'not ok - %s\n' "$1" >&2; failed=$((failed + 1)); }
expect_success() { local name=$1; shift; if "$@" >/dev/null 2>&1; then pass "$name"; else fail "$name"; fi; }
expect_failure() { local name=$1; shift; if "$@" >/dev/null 2>&1; then fail "$name"; else pass "$name"; fi; }

byid_root="$tmp_dir/by-id"; tty_root="$tmp_dir/tty"; mkdir -p "$byid_root" "$tty_root"
target="$tty_root/ttyFAKE"; : > "$target"; port="$byid_root/usb-DUT"; ln -s "$target" "$port"
state_dir="$tmp_dir/state"; audit_dir="$tmp_dir/audit"; args_file="$tmp_dir/tio-args"; herdr_log="$tmp_dir/herdr.log"
base=(--operator-interactive --pane-name DUT-console --port "$port" --baud 115200 --data-bits 8 --parity mark --stop-bits 2 --flow-control hard --human-tio-stopped --direct-open-approved --state-dir "$state_dir" --audit-dir "$audit_dir")

export TIO_OPERATOR_TESTING=1 TIO_OPERATOR_TEST_BYID_ROOT="$byid_root" TIO_OPERATOR_TEST_TTY_ROOT="$tty_root" TIO_OPERATOR_TIO_BIN="$repo_dir/tests/fake-tio-operator.sh" TIO_OPERATOR_TIO_ARGS="$args_file"
expect_failure 'operator helper rejects missing direct-open approval' \
  "$helper" --operator-interactive --pane-id w1:p9 --pane-name DUT-console --port "$port" --baud 115200 --data-bits 8 --parity mark --stop-bits 2 --flow-control hard --human-tio-stopped --state-dir "$state_dir" --audit-dir "$audit_dir"
expect_failure 'operator helper rejects arbitrary Tio flags' \
  "$helper" --pane-id w1:p9 "${base[@]}" --map INLCR
expect_success 'operator helper runs exact allowlisted Tio command' \
  "$helper" --pane-id w1:p9 "${base[@]}"
expected="--baudrate 115200 --databits 8 --parity mark --stopbits 2 --flow hard $target"
[[ $(<"$args_file") == "$expected" ]] && pass 'operator command contains no extra Tio flags' || fail 'operator command contains no extra Tio flags'
audit_file=$(find "$audit_dir" -type f -name '*.audit' | head -n 1)
[[ -n $audit_file && ! -e $state_dir/operator-interactive.lock ]] && pass 'operator exit audits and releases lock' || fail 'operator exit audits and releases lock'

mkdir -p "$state_dir/active.lock"
expect_failure 'operator helper refuses concurrent agent session' \
  "$helper" --pane-id w1:p9 "${base[@]}"
rmdir "$state_dir/active.lock"

export HERDR_ENV=1 TIO_HERDR_BIN="$repo_dir/tests/fake-herdr.sh" TIO_FUSER_BIN="$repo_dir/tests/fake-fuser.sh" TIO_FAKE_HERDR_LOG="$herdr_log"
expect_failure 'launcher refuses missing UART settings before pane creation' \
  "$launcher" --operator-interactive --pane-name DUT-console --port "$port" --baud 115200
[[ ! -e $herdr_log ]] && pass 'missing inputs do not call Herdr' || fail 'missing inputs do not call Herdr'
expect_success 'launcher creates and runs only a shell-foreground target pane' "$launcher" "${base[@]}"
grep -Fq 'pane split --current --direction right' "$herdr_log" && grep -Fq 'pane process-info --pane w1:p9' "$herdr_log" && grep -Fq 'pane rename w1:p9 DUT-console' "$herdr_log" && grep -Fq 'pane run w1:p9 ' "$herdr_log" && ! grep -Eq 'send-text|send-keys|pane read|pane close' "$herdr_log" && pass 'launcher uses correct target-pane preflight without serial-pane input control' || fail 'launcher uses correct target-pane preflight without serial-pane input control'

: > "$herdr_log"
export TIO_FAKE_HERDR_UNSAFE=1
expect_failure 'launcher refuses unsafe target-pane process state' "$launcher" "${base[@]}"
! grep -Fq 'pane run ' "$herdr_log" && pass 'unsafe target pane never starts Tio helper' || fail 'unsafe target pane never starts Tio helper'
unset TIO_FAKE_HERDR_UNSAFE

: > "$herdr_log"
export TIO_FAKE_FUSER_STATUS=0
expect_failure 'launcher refuses a held serial target' "$launcher" "${base[@]}"
! grep -Fq 'pane split ' "$herdr_log" && pass 'held target never creates a pane' || fail 'held target never creates a pane'

unset TIO_OPERATOR_TESTING TIO_OPERATOR_TEST_BYID_ROOT TIO_OPERATOR_TEST_TTY_ROOT TIO_OPERATOR_TIO_BIN TIO_OPERATOR_TIO_ARGS HERDR_ENV TIO_HERDR_BIN TIO_FUSER_BIN TIO_FAKE_HERDR_LOG TIO_FAKE_FUSER_STATUS
printf '%s passed; %s failed\n' "$passed" "$failed"
((failed == 0))
