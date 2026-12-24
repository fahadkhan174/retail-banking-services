# ADR-004: Outbox, inbox and ordering

Status: Proposed

## Context

Saving state and sending an event are writes to two systems; a crash between them loses or invents an event. Kafka gives at-least-once delivery ("messages are never lost but may be redelivered") and keeps order only inside one partition.

## Decision

- **Outbox.** A service writes its events to `outbox_events` **in the same transaction** as its state. A **single poller per service**, guarded by a database advisory lock, reads unpublished rows **ordered by `id`** and publishes them, then sets `published_at`. `FOR UPDATE SKIP LOCKED` is used **only** when `banking.outbox.poller.concurrency` is greater than 1.
- **Kafka key.** `transferId` for saga events (all events of one transfer land in one partition); `accountId` for account lifecycle events.
- **Inbox.** Every consumer inserts `(consumer, event_id)` into `inbox_processed_events` in the **same transaction** as the handler's effects. The primary key is `(consumer, event_id)`: a second delivery hits the key, is acknowledged and skipped.

## Consequences

- The outbox trades "lost event" for "duplicate event"; the inbox makes duplicates harmless. Together: effectively-once processing.
- **Ordering is best-effort.** The poller can publish a lower `id` after a higher one (a crash and restart). No consumer may rely on order: consumers must tolerate duplicates and reordering. The transfer FSM (lesson 44) **parks** an event that arrives too early and replays it after the next transition.
- One poller per service is a deliberate throughput limit; raising `poller.concurrency` is a later, measured step.
