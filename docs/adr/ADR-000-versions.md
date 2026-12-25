# ADR-000: Verified versions

Status: Accepted

## Context

`prompt.md` pins versions it never checked ("version pins are unverified claims"). Building on a version that does not exist costs days. Checked on 2026-12-19 with `./dev.ps1 versions` (Maven Central metadata, the npm registry, Docker Hub and Quay) and by reading the BOMs listed under *Compatibility*. GA releases only: no milestones, no RC.

## Decision

The course pins the versions in the **Pinned** column. Every lesson was written and tested against them. A newer GA that exists today is in **Newest GA**; we do not move to it mid-course.

| Tool | Pinned | Newest GA (2026-12-19) | Source | Note |
|---|---|---|---|---|
| Java (Temurin) | 25 | n/a | lesson 03 | `maven.compiler.release=25` |
| Maven (wrapper) | 3.9.11 | n/a | repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.11/ | explicit Central URL in `.mvn/wrapper`, never a company mirror |
| Spring Boot | 4.2.0 | 4.2.1 | Maven Central `spring-boot-dependencies` | manages Spring Framework 7.1.0, Security 7.2.0, Hibernate 7.4.15.Final, Flyway 12.11.0, Kafka 4.4.0, Lettuce 7.8.0, PostgreSQL driver 42.7.14, Testcontainers 2.0.5, JUnit 6.1.3, Lombok 1.18.48, JSpecify 1.0.1, Tomcat 11.0.27, Micrometer 1.18.0, OpenTelemetry 1.68.0 |
| Spring Cloud | 2026.0.0 | 2026.0.1 | Maven Central `spring-cloud-dependencies` | its BOM sets `spring-boot.version` 4.2.0 |
| Spring Cloud Gateway Server MVC | 5.1.0 | 5.1.1 | BOM above | `spring-cloud-starter-gateway-server-webmvc` |
| springdoc | 3.2.1 | 3.3.0 | Maven Central | only the `-api` artifact in services (lesson 17) |
| openapi-generator (Maven plugin) | 7.28.0 | 7.28.0 | Maven Central, generator docs v7.28.0 | `useSpringBoot4` + `useJackson3` exist |
| Spotless (Maven plugin) | 3.12.0 | 3.12.0 | Maven Central | google-java-format is chosen in lesson 13 |
| google-java-format | 2.0.0 | 2.0.0 | Maven Central | Spotless formatter (lesson 13). 1.33.0, 1.35.0 and 1.36.1 also ran with Spotless 3.12.0 on JDK 25; 1.37.0 failed with `InvocationTargetException` (cause not diagnosed). 2.0.0 reformats more code than 1.x |
| Error Prone (compiler plugin) | 2.53.0 | 2.54.0 | Maven Central | lesson 14; needs JDK 21+; every `-Xep...` flag inside the one `-Xplugin:ErrorProne` argument; `.mvn/jvm.config` required on JDK 25 (proved, lesson 14) |
| NullAway | 0.14.4 | 0.14.4 | Maven Central | lesson 14; needs Error Prone 2.36+; checks only `@NullMarked` packages |
| JaCoCo | 0.8.16 | 0.8.16 | Maven Central | lesson 14; 80% line and branch on `domain`, `command`, `query` |
| maven-build-cache-extension | 1.3.0 | n/a | Maven Central | `.mvn/extensions.xml` (lesson 13) |
| Testcontainers | 2.0.5 | 2.0.5 | Boot BOM | artifacts `testcontainers-postgresql`, `testcontainers-kafka` |
| JUnit (BOM) | 6.1.3 | 6.1.3 | Boot BOM | |
| ArchUnit | 1.5.1 | 1.5.1 | Maven Central | `archunit-junit5` |
| Resilience4j | 2.4.0 | 2.4.0 | Maven Central | the plain library, no starter (lessons 42-43) |
| Lombok | 1.18.48 | 1.18.48 | Boot BOM | |
| Vite | 8.4.2 | 8.4.4 | npm | lesson 63 |
| TypeScript | 7.0.2 | 7.1.2 | npm | |
| React | 19.3.1 | 19.3.1 | npm | |
| Tailwind CSS | 4.3.5 | 4.3.5 | npm | |
| orval | 8.53.0 | 8.54.0 | npm | needs Node 22.18+ |
| Postgres | 17 | n/a | Docker Hub `library/postgres:17` | 17.12 when checked |
| Redis | 7.4 | n/a | Docker Hub `library/redis:7.4` | |
| Kafka (image) | `apache/kafka:4.4.0` | n/a | Docker Hub | the Kafka that Boot 4.2.0 manages |
| Kafka UI | `provectuslabs/kafka-ui:v0.7.2` | n/a | Docker Hub | fallback `docker.io/kafbat/kafka-ui:v1.5.1` if 0.7.2 cannot talk to Kafka 4.4 (lesson 10) |
| Keycloak | 26.8.2 | 26.8.3 | Quay `keycloak/keycloak` | |
| Prometheus | `prom/prometheus:v3.16.0` | n/a | Docker Hub | |
| Jaeger | `jaegertracing/jaeger:2.23.0` | n/a | Docker Hub | |
| Base images (lesson 58) | `eclipse-temurin:25-jre-noble`, `maven:3.9.11-eclipse-temurin-25`, `node:24-alpine` | n/a | Docker Hub | |

Nothing printed `NOT FOUND`. Every pinned Maven version also exists as a `.pom` on Central (checked one by one).

### Compatibility (the script cannot tell)

- **Jackson 3 is managed by Boot 4.2.0:** `spring-boot-dependencies-4.2.0.pom` sets `jackson-bom.version` 3.1.8 (and `jackson-2-bom.version` 2.21.8 for libraries that still need Jackson 2). https://repo.maven.apache.org/maven2/org/springframework/boot/spring-boot-dependencies/4.2.0/spring-boot-dependencies-4.2.0.pom
- **openapi-generator 7.28.0 can emit Jackson 3:** its Spring generator documents `useJackson3` ("only allowed when `useSpringBoot4` is set"). https://github.com/OpenAPITools/openapi-generator/blob/v7.28.0/docs/generators/spring.md. Lesson 17 proves it with a `tools.jackson` round trip.
- **Spring Cloud 2026.0.x targets Boot 4.2:** the `spring-cloud-dependencies-2026.0.0.pom` sets `spring-boot.version` 4.2.0 and `spring-cloud-gateway.version` 5.1.0. https://repo.maven.apache.org/maven2/org/springframework/cloud/spring-cloud-dependencies/2026.0.0/spring-cloud-dependencies-2026.0.0.pom

No answer was "no", so the `prompt.md` §1 Jackson 2 fallback is not needed. The other §1 fallback, a WebFlux gateway, is **not** expected: `TokenRelay` works in Spring Cloud Gateway Server MVC (lesson 52 proves it).

## Consequences

- Newer GAs exist for Boot (4.2.1), Cloud (2026.0.1) and several tools. Moving is a deliberate later change with its own ADR; re-run `./dev.ps1 versions` first.
- Later lessons add rows or notes here (Spotless formatter pin in 13, Error Prone and Lombok `jspecify` in 14, generator and Jackson 3 in 17, Bucket4j in 53, Nimbus JOSE+JWT in 71, `jose` in 72).
- The Maven wrapper must keep only `repo.maven.apache.org` URLs (`.mvn/wrapper/maven-wrapper.properties`).
