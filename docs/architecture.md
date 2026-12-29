# Swift package architecture

Keep the upstream repository intact. A root SwiftPM manifest exposes a single
LeoProfanity library. Compile the English JSON array as Swift literals to avoid
runtime file access, bundle lookup failures and external dependencies. A test
compares the literals with the upstream JSON in the checkout.

Each Sendable filter owns an ordered active list, a lookup set, named dictionary
snapshots and an independent allowlist. Scan complete tokens, preserving source
ranges for reporting and masking. Use the same boundaries across operations so
a check before cleaning cannot skip a match. No shared mutable state, storage,
network, app integration or JavaScript execution is required.

Verify with Swift Testing and an isolated consumer resolving a local Git snapshot.
