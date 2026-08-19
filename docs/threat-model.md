# Threat model and limitations

The scripts prevent ordinary mistakes: accidental UART defaults, read-only device access through the supported commands, control-line changes, raw flags, binary writes, duplicated confirmation references, and overlapping guarded sessions.

They do not provide a hardware security boundary against a malicious process with the same Unix identity. A process that can directly open the UART can bypass repository scripts, and a process that can alter the state directory can erase confirmation history. For meaningful enforcement, run the agent without serial-device permission in read-only mode and delegate any approved read-write broker/session to a separately controlled account or service.

Current chat confirmations are intentionally policy-only. Cryptographically signed, payload-bound approvals are planned future work and are not implemented here.
