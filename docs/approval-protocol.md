# Approval protocol

Before every serial write, Codex must show the human the exact escaped payload, SHA-256, byte count, port, complete UART tuple, session duration, and read bound. The human must separately confirm that exact operation. The confirmation is passed as a fresh `--chat-confirmation-ref`; references cannot be reused within the configured state directory.

This reference is **policy-only**. It documents the human conversation and prevents accidental reuse, but it cannot prove that a human approved a command or stop a same-privilege process from bypassing the scripts. Do not describe it as authentication or cryptographic authorization.

Signed, payload-bound approvals with a human-held private key are future work. Until that feature exists, hard enforcement additionally requires OS-level separation: the agent must not share the human's serial-device privileges and must be unable to alter the approval/audit authority.
