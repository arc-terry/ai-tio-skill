---
name: tio-serial-console
description: Safely inspect a human-managed Tio serial log or run one explicitly approved, bounded Tio text session; use for serial-console work, not general terminal access.
---

# Tio serial console

Default to read-only. Read only the configured serial log with `scripts/tio-agent-guard read`; never open or control `/dev/tty*`, invoke `tio`, or infer a port in this mode.

Use read-write only after the user explicitly supplies: `--enable-read-write`, one exact port, every UART option, `--human-tio-stopped`, a bounded session, and a fresh chat-confirmation reference for this exact payload. Invoke `scripts/tio-agent-guard write` with those values and a text payload file.

Never supply defaults, reuse a confirmation reference, pass raw Tio flags, or enable DTR, RTS, BREAK, transfers, binary data, or nonprintable data. The helper records hashes and metadata only, then returns to read-only.

Chat-confirmation references are a workflow policy, not cryptographic proof. Read [docs/approval-protocol.md](docs/approval-protocol.md) before read-write work and [docs/operator-runbook.md](docs/operator-runbook.md) for the human handoff.
