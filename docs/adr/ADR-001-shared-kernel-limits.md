# ADR-001: Limits of the shared kernel

Status: Accepted

## Context

Five services need the same plumbing: request context, error format, outbox, security setup, PII masking, test support. Copying it five times drifts; sharing too much couples the services so that one schema change forces every service to deploy together.

## Decision

- The `shared/*` modules (`banking-common-core`, `-crypto`, `-pii`, `-security`, `-outbox`, `-test`) are **libraries with no business rules, no entities and no endpoints**. Anything about accounts, transfers or fraud lives in a service.
- Services share code **only** through these modules. A service never depends on another service's artifact.
- Each shared module ships a Spring Boot **auto-configuration**. Its beans are switched on and tuned by `banking.*` properties, so a service opts in by adding the dependency and sets behaviour in `application.yml`.
- **Rejected alternative:** one shared "common entities" jar (`Account`, `Transfer` as JPA classes used by every service). It ties the deployments and the database schemas together: a column change in the ledger would need a coordinated release of all services.

## Consequences

- Small duplication between services (a similar DTO, a similar mapper) is fine and cheaper than coupling.
- Every shared module needs its own tests, since a bug there reaches all services.
- Reviewers reject any PR that adds a domain concept to `shared/*`; lesson 33 turns part of this into an ArchUnit rule.
