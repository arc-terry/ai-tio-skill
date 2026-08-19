# Safety contract

## Read-only

Read-only is the default and requires only a human-managed append-only log. The human `tio` process exclusively owns the UART. The agent must not open, configure, write to, reset, lock, enumerate for access, or otherwise control `/dev/tty*`. `tio-log-read` rejects device paths, symlinks, FIFOs, sockets, and non-regular files before reading.

## Read-write

Read-write is an exceptional, one-session mode. It requires an explicit enablement flag, canonical port, baud rate, data bits, parity, stop bits, flow control, stopped-human-Tio attestation, session limit, read limit, audit directory, state directory, payload file, and a new confirmation reference. There are no serial defaults.

The scripts reject DTR, RTS, BREAK, transfers, binary or nonprintable payloads, arbitrary Tio arguments, duplicate confirmation references, unsafe ports, and concurrent sessions. They close the child Tio process through normal exit, error, timeout, or signal traps and return to read-only.

Audit records contain timestamps, session metadata, payload digest and size, confirmation-reference digest, and result status. They intentionally do not contain payload text or raw serial output.
