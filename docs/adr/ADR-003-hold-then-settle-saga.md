# ADR-003: Hold-then-settle saga

Status: Proposed

## Context

A transfer changes two accounts in the ledger and also touches the transfer service, Redis (fraud limits) and Kafka. Each service owns its database, so there is no single transaction across them, and a crash can hit between any two steps. Two-phase commit would hold locks across services and needs a coordinator that must never die.

## Decision

- **Choreography.** No coordinator: each service commits its own local transaction and reacts to events published by the others.
- **Hold-then-settle.** Step 1: the ledger places a **hold** on the source account only (a promise, not a ledger entry). Step 2, after the transfer service agrees (`SettlementRequested`): one local transaction locks **both** accounts in sorted order and posts debit and credit, and the hold becomes `SETTLED`.
- **Compensation = release the hold.** A failure after step 1 releases the hold in the ledger's own transaction. There is nothing to un-post because nothing was posted. No database rollback across services.
- **Ledger-side fencing.** If a cancel (`TransferCancelRequested`) reaches the ledger before the hold exists, the ledger writes a `CANCELLED_BEFORE_HOLD` tombstone and answers `HoldReleased`. A late `TransferInitiated` finds the tombstone, emits `HoldFailed{CANCELLED}` and creates no hold.
- **The ledger is authoritative** when `TransferSettled` and a cancel race: if the postings exist, the transfer is `COMPLETED`.

## Consequences

- The full flow is spread over several services. We compensate with the transfer FSM, a reaper for stuck transfers, this ADR, the diagram in `ARCHITECTURE.md` (lesson 15) and end-to-end tests of every path (lesson 47).
- Every path needs a test: happy path, frozen destination, timeout before the hold, duplicate and reordered events.
