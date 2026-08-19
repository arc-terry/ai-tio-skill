#!/usr/bin/env bash
set -euo pipefail

printf '%s\n' "$*" > "${TIO_OPERATOR_TIO_ARGS:?}"
exit 0
