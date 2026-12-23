# Bundled Browser Extensions (MV3)

> Mirrors the private extension sources (`extensions/`) — pure declarative specification.

All three bundled extensions use Chrome **Manifest V3** and include a pinned RSA public `key` so Chromium derives a deterministic 32-character extension ID (`a..p`) across every profile. Master copies remain strictly read-only and are staged per profile into `<profile_dir>/Unpacked Extensions/`.

| Extension | Policy Tier | Auto-Pin Eligible | Primary Purpose |
|---|---|---|---|
| [`autofill.md`](./autofill.md) | **Required** | No | Automated Discord login/2FA autofill and one-shot token login |
| [`token-extractor.md`](./token-extractor.md) | **Optional** | Yes | On-demand user-triggered token copy from active Discord tab |
| [`uid-scraper.md`](./uid-scraper.md) | **Optional** | Yes | On-demand public Discord UID snowflake copy from active tab |
