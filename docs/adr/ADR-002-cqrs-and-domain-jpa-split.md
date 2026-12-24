# ADR-002: CQRS packages and the domain / JPA split

Status: Accepted

## Context

A service that mixes business rules, JPA annotations and read queries in one class cannot be unit-tested without a database, and a query "just this once" inside a command handler hides a coupling. Each service needs one predictable layout.

## Decision

Every service has four packages under `com.bank.<service>`: `domain`, `command`, `query`, `infrastructure`. JPA code sits in `command/persistence`.

- `command` never imports `query`, and `query` never imports `command`. Both may use `domain`.
- `domain` is **pure Java**: no `org.springframework..`, no `jakarta.persistence..`, and no `Instant.now()` without an injected `Clock`.
- JPA **entities are separate classes** (`AccountEntity`), converted by **hand-written mappers** (`AccountMapper`). No MapStruct: the mapping is small, explicit and debuggable.
- `@Version` (optimistic locking) lives on the entity and is carried on the aggregate as a plain `long`.
- Repositories are **ports**: interfaces owned by `domain`, implemented in `command/persistence`.

## Consequences

- **Cost:** more classes and mapper code than annotating the domain class directly.
- **Why we pay it:** every business rule is testable in plain JUnit without Spring or a database, which makes the 80% coverage gate easy and keeps JPA quirks (lazy proxies, no-arg constructors, `null` ids before saving) out of the rules.
- Lesson 33 enforces these rules with ArchUnit, so a violation fails the build.
