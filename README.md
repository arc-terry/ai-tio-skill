# Tio Serial Console skill

`tio-serial-console` is a Codex skill for a Tio-managed serial console. It has two deliberately separate modes:

- **Read-only (default):** a human's `tio` process owns the UART. Codex reads a validated serial log only.
- **Read-write:** one bounded, text-only Tio session, after the human has stopped their `tio` process and supplied every serial parameter plus a fresh confirmation reference for the exact write.
- **Operator-interactive:** an explicitly requested, human-owned Tio UI in a new Herdr pane. Codex starts the allowlisted process but never types into its terminal.

Install this repository as a skill directory named `tio-serial-console`, then invoke it normally or with `$tio-serial-console`.

## Safety boundary

Read-only commands never invoke Tio or open a serial device. Read-write commands fail closed unless all required arguments are explicit. They reject device defaults, unsafe paths, control-line options, transfers, raw pass-through flags, non-text data, duplicate confirmation references, and concurrent sessions. Audit logs record metadata and hashes—not serial payload content.

Read [docs/safety-contract.md](docs/safety-contract.md) before use. Copy [config/tio-agent.example.env](config/tio-agent.example.env) to an ignored local file only for non-secret directory and log-path values; it deliberately contains no port or UART defaults.

## Quick use

Read an existing human-managed log:

```bash
scripts/tio-agent-guard read --log /absolute/path/to/human-tio.log --lines 100
```

For a write, first prepare a text file and obtain a fresh chat confirmation that identifies its digest, port, UART tuple, and session bound. Then supply every required argument. See the runbook for the full command and handoff checklist.

Operator-interactive mode requires a `/dev/serial/by-id/...` path and explicit values for baud rate, data bits, parity, stop bits, and flow control. It directly opens the selected port only after the operator attests that other users are stopped and approves the opening. See the runbook; do not use it to automate DUT input.

## Development

```bash
tests/run.sh
bash -n scripts/tio-agent-guard scripts/tio-log-read scripts/tio-rw-session
python3 /home/terry_yu/.codex/skills/.system/skill-creator/scripts/quick_validate.py .
```

Tests use a fake Tio executable and test-only regular files; they never access `/dev`.
