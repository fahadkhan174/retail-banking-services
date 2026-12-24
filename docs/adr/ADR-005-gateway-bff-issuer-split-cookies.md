# ADR-005: Gateway as BFF, issuer split and cookies

Status: Proposed

## Context

The browser is the least trusted place: any script on the page (XSS) can read what the page can read. Keycloak is reached by two addresses: `http://localhost:8081` from the browser and `http://keycloak:8080` from containers, and the token's `iss` must be one fixed string that services can compare.

## Decision

- **The gateway is the OAuth2 client** (Authorization Code with PKCE `S256`, a confidential client with a secret). It keeps the **server-side session in Redis**. The browser holds only an `HttpOnly` session cookie and **never a token**.
- **`KC_HOSTNAME=http://localhost:8081`**, so Keycloak writes the public URL into every token's `iss`, whichever address was used. Services fetch keys from the internal URL with `jwk-set-uri` and compare `iss` to `banking.security.expected-issuer` (the public URL). They do **not** use `issuer-uri` discovery, because the discovery document's `jwks_uri` also starts with `localhost:8081`, which a container cannot reach.
- **Cookies:** `SameSite=Lax` by default (D5: the login redirect comes back from another site, so `Strict` would drop the cookie). `Secure` is off locally and on in the `hardened` profile.
- **Rejected alternative:** keep the tokens in the SPA (`localStorage` or memory). Any XSS then steals them.

## Consequences

- The gateway holds state, so a Redis loss logs everyone out. That is acceptable: a login takes seconds and no money is lost.
- Two URLs for one Keycloak must be remembered in every service's configuration (lesson 35).
- The `banking-e2e` direct-grant client exists for local scripts only and must not exist in production.
