# n0hup // RELAY network tools

Static, buildless tools at https://n0hup.nl/tools/. English UI; shared RELAY palette and typography. No browser dependencies, API keys, additional paid infrastructure, tracking or persistent result storage. RELAY/Yandex DNS use a bounded HTTPS API on the existing RELAY VPS. Requests run only after submission. Clipboard export is explicit. API values are rendered as text, never HTML.

## Repository and deployment

- Existing repository: https://codeberg.org/n0hup/pages.git
- Deployment branch: `pages` (the repository default is `master`; do not deploy there).
- Existing local checkout: `/Users/ap/Documents/Codeberg/relay-pages`.
- Baseline inspected: `6904fda3dccd2245029f0547eeac5c0542eea6e3`; live homepage matched byte-for-byte on 2026-12-02 (Asia/Baku).
- Publish static files directly with `git push origin pages:pages`; no build step or new hosting service. Preserve existing Codeberg Pages/custom-domain setup. The repository contains no CI deployment workflow; server-side webhook configuration was not inspected.
- Existing GitHub and GitVerse mirrors were observed in the original checkout, but are not needed for Codeberg publication and are not updated by this change.
- Verify the remote branch SHA and fetch the deployed HTML/JS after pushing. A successful push alone is not evidence of completed deployment.
- Roll back this update with `git revert <update-commit>` on a freshly synchronized `pages` branch, then push normally. Never force-push.

## Providers and constraints

| Tool | Provider | Limits |
| --- | --- | --- |
| GeoIP | `https://ipinfo.io/json` | Unauthenticated, rate-limited; availability/fields may change. City is approximate. Reports only the request's address family, not a dual-stack test. |
| DNS | RELAY server resolver (default), Yandex Basic via RELAY (second), then Cloudflare/Google direct JSON DoH | Explicit user selection; no silent provider fallback. Cannot identify the system resolver or prove DNS leaks. Supports IDNs, underscore names and reverse PTR names. |
| RDAP | `https://rdap.org/domain/…` then registry | ccTLD coverage, redaction and CORS vary. Direct-query link remains available. Failures do not establish domain availability. |
| ASN | RIPEstat AS Overview | RIS routing visibility is not reachability; transit-only ASNs may appear unannounced. |
| Subnet | Local arithmetic | IPv4 only, /0–/32; /31 point-to-point, /32 host. |
| WebRTC | Google STUN | No media permissions. Eight-second limit, closes peer connection. Hidden/mDNS addresses and partial results are explicitly explained. |

For RELAY/Yandex DNS, RELAY receives the visitor IP and query, while the upstream resolver sees the VPS as the client. Other lookup providers receive the visitor IP and requested resource. No diagnostics run on page load. HTTP APIs time out after 15 seconds, show errors/rate limits and re-enable the form. Full arbitrary HTTP response headers and genuine DNS leak tests are not implemented; the directory explains the static-browser limitations.

Provider documentation: [Google JSON DoH](https://developers.google.com/speed/public-dns/docs/doh/json), [Cloudflare JSON DoH](https://developers.cloudflare.com/1.1.1.1/encryption/dns-over-https/make-api-requests/dns-json/), [RIPEstat AS Overview](https://stat.ripe.net/docs/data-api/api-endpoints/as-overview), [RDAP.org](https://about.rdap.org/), [IPinfo](https://ipinfo.io/developers).

## Validation

Run `node --test tests/network-tools.test.mjs` and `node --check tools/tools.mjs`. Serve the repository root with any static HTTP server to exercise the browser UI.

Checked before publication on 2026-12-02:
- 4 Node test groups, including 165 subnet/prefix combinations checked against independent BigInt arithmetic, boundary cases, invalid inputs, IDN/underscore normalization, ASN range and DNS NXDOMAIN handling.
- Real browser success: GeoIP, ASN AS3333, RDAP example.com, subnet 192.0.2.10/24, clipboard export, WebRTC ICE gathering with host/mDNS and server-reflexive candidates.
- Narrow/mobile layout at 390px: no horizontal overflow. Existing homepage translation still loads; the new tools content intentionally stays English.
- Google and Cloudflare DNS requests timed out on the test connection; timeout handling worked. Network-dependent functionality can vary by resolver, network and provider limits.

## RELAY DNS update — 2026-12-02

The endpoint is `https://bbs.n0hup.nl/api/dns`, with fixed `relay` and `yandex` resolver choices. RELAY uses the VPS system resolver; Yandex uses Basic DNS from the same VPS. Queries reflect the server location, not the visitor device. Browser-to-RELAY uses HTTPS; VPS queries use ordinary DNS over TCP. The UI reports the selected resolver, vantage point and query duration. No silent fallback.

HTTPS certificate validation, allowed-origin CORS and real A-record responses for both modes were verified externally. The six server tests pass. Nginx and relay-dns are active; relay-dns and the certificate renewal timer are enabled.
