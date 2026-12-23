# Proxy Policy

Enforces an offline, unauthenticated endpoint-only proxy contract per profile.

## Allowed Schemes & Normalization

- **Schemes**: `http`, `https`, `socks4`, `socks5` (defaulting to `http` when omitted).
- **Host**: Validated hostname (RFC labels, max `253` chars), IPv4 literal, or IPv6 literal (`[host]:port` required when scheme or ambiguous colons appear).
- **Port**: Integer TCP port strictly in `1..65535` (booleans rejected).

## Explicit Rejection Rules

- Any authority containing `@`, `/`, `?`, or `#` fails with `ProxyValidationError`.
- Authenticated proxy strings (`user:pass@host:port`) are strictly unsupported and refused before persistence.
- Legacy `proxy_username` and `proxy_password` fields are ignored/stripped in memory on catalog load and blocked from saving.

## Runtime Launch & Reachability Check

- Invalid or disabled proxy records emit zero launch flags (fail-safe direct mode).
- Valid enabled records emit a single `--proxy-server=<scheme>://<host>:<port>` argument (bracketing IPv6 literals automatically).
- Interactive reachability checks run asynchronously via `JobManager` with bounded timeout (`default 8s`, `1..60s`).
