# Agent instructions

Treat the safety contract as a product requirement. Do not weaken read-only isolation, add UART defaults, record payload contents, or turn a chat confirmation reference into a claim of cryptographic authorization.

For future Herdr collaboration, assign an independent reviewer to safety changes and keep hardware interaction disabled in tests. Do not use a real serial device for repository validation.

An operator-interactive serial pane is human-owned after launch. Agents must not use `herdr pane send-text`, `herdr pane send-keys`, `herdr pane read`, or `herdr pane close` on it unless the user specifically authorizes that individual action.
