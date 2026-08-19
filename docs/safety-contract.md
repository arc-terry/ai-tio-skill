# Safety contract

## Read-only

Read-only is the default and requires only a human-managed append-only log. The human `tio` process exclusively owns the UART. The agent must not open, configure, write to, reset, lock, enumerate for access, or otherwise control `/dev/tty*`. `tio-log-read` rejects device paths, symlinks, FIFOs, sockets, and non-regular files before reading.

## Read-write

Read-write is an exceptional, one-session mode. It requires an explicit enablement flag, canonical port, baud rate, data bits, parity, stop bits, flow control, stopped-human-Tio attestation, session limit, read limit, audit directory, state directory, payload file, and a new confirmation reference. There are no serial defaults.

The scripts reject DTR, RTS, BREAK, transfers, binary or nonprintable payloads, arbitrary Tio arguments, duplicate confirmation references, unsafe ports, and concurrent sessions. They close the child Tio process through normal exit, error, timeout, or signal traps and return to read-only.

Audit records contain timestamps, session metadata, payload digest and size, confirmation-reference digest, and result status. They intentionally do not contain payload text or raw serial output.

## Operator-interactive

Operator-interactive is an explicit exception to default read-only, not a variant of agent read-write. It starts a human-owned Tio process in a newly created Herdr pane using only `--baudrate`, `--databits`, `--parity`, `--stopbits`, `--flow`, and an exact `/dev/serial/by-id/...` path. It requires a complete UART tuple, a stopped-human-Tio attestation, direct-open approval, a shell-foreground target pane, no active guarded session, and no detected existing device holder.

Codex never sends terminal text, keys, payloads, or automated responses to that pane. The operator types all DUT input and exits Tio. Tio's direct port opening may have platform/device-specific line-state effects; this mode does not claim to suppress them.
