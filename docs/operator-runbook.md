# Operator runbook

## Read-only

1. Start and operate `tio` yourself; configure it to append to a regular log outside `/dev`.
2. Give Codex only that absolute log path.
3. Use `scripts/tio-agent-guard read --log ...`. The agent must not receive a port in this mode.

## Read-write handoff

1. Stop the human `tio` process and confirm it has released the UART.
2. Choose the exact port and all UART settings. Do not let Codex guess any value.
3. Prepare a small, printable text-only payload file.
4. Review the displayed payload digest, target, and bounds; send a separate chat confirmation for this write.
5. Run the guarded write command with a new confirmation reference.
6. Inspect the metadata-only audit record. The session has returned to read-only when the command exits.

Example shape (replace every placeholder explicitly):

```bash
scripts/tio-agent-guard write --enable-read-write --port /dev/ttyUSB0 \
  --baud 115200 --data-bits 8 --parity none --stop-bits 1 --flow-control none \
  --human-tio-stopped --session-seconds 20 --read-bytes 4096 \
  --state-dir /absolute/runtime/state --audit-dir /absolute/audit \
  --chat-confirmation-ref CHAT-EXACT-WRITE-001 --payload-file /absolute/payload.txt
```

The command does not capture raw serial output in its audit log. A site that needs retained serial traffic must arrange a separate, approved logging design without weakening this contract.
