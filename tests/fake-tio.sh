#!/usr/bin/env bash
set -euo pipefail

[[ -n ${TIO_FAKE_MARKER:-} ]] && printf 'invoked\n' >> "$TIO_FAKE_MARKER"
printf 'fake-tio-read-response\n'
cat >/dev/null
