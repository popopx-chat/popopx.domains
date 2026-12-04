# POPOPX · domains.popopx.chat

The official domain safety disclosure and ecosystem index for POPOPX. This is a single-page static site with no build step, no cookies, and no external requests. It shows users how to verify official POPOPX domains, how to recognize phishing look-alikes, and where every official entry point lives.

- Site: `https://domains.popopx.chat/` (live; re-checked 2026-12-05: A record + HTTPS 200)
- Flagship site: `https://popopx.chat/`
- Contact: `chat@popopx.chat`
- Source: `https://github.com/popopx-chat/popopx.domains`
- Last verified: 2026-11-27 (rows 05 and 06 re-checked 2026-12-05: A record + HTTPS 200)

## Official domain list

| # | Domain | Purpose | Status |
|---|---|---|---|
| 01 | `popopx.chat` | Flagship site and the `/i/v1/` private-invite landing page | Online |
| 02 | `node.popopx.chat` | Mac Node edge intelligence hub and desktop downloads | Online |
| 03 | `mp.popopx.chat` | Service Suite business accounts and zero-knowledge channel toolkit | Online |
| 04 | `bot.popopx.chat` | Bot Studio self-hosted bot workbench | Online |
| 05 | `status.popopx.chat` | Real-time infrastructure operational status monitor | Online (re-checked 2026-12-05) |
| 06 | `domains.popopx.chat` | Official domain safety disclosure page (this page) | Online (re-checked 2026-12-05) |
| 07 | `smp1.example.invalid` | Official encrypted message relay (SMP Relay); `smp2` through `smp8` provide the same service under the same domain | Online |
| 08 | `bpay.example.invalid` | Non-custodial BTCPay Lightning payment bot | Online (login protected) |
| 09 | `github.com/popopx-chat` | Official open-source code and signed, notarized release source | Online |

Statuses reflect the 2026-11-27 verification except rows 05 and 06, which were re-checked on 2026-12-05.

Any address not on this list is unofficial, including look-alikes with similar spelling, hyphenated variants, other top-level domains, and "backup entry points." Relay and payment nodes provide API services only; their bare domains do not serve web pages.

## Verification

Use either method below and confirm that the full hostname matches the certificate SAN:

```bash
dig +short A popopx.chat
# Measured 2026-11-27: A record confirmed (address redacted in this public repository)

printf '' | openssl s_client -connect popopx.chat:443 -servername popopx.chat 2>/dev/null \
  | openssl x509 -noout -subject -dates -text | grep -A1 "Subject Alternative Name"
# Measured 2026-11-27: subject= /CN=popopx.chat
# SAN: DNS:popopx.chat, DNS:www.popopx.chat
# Issuer: Let's Encrypt, valid 2026-11-13 to 2027-02-11
```

macOS ships LibreSSL, which does not support `x509 -ext`, so the command above extracts the SAN with `-text | grep`.

In the browser, click the padlock in the address bar and confirm that the certificate is issued by a trusted authority and that its SAN contains the exact hostname you are visiting. Be wary of typo-squatting and homograph domains that are not on the official list; verify only by an exact, character-for-character match of the full hostname against the list. Official internationalized domain names are also encoded with an `xn--` prefix, so the prefix by itself is not a spoofing signal.

## Page constraints

- **Zero external requests**: the page makes 8 requests, all same-origin: one HTML document, `assets/site.css`, `assets/theme.js`, `assets/site.js`, `img/popopx-mark.svg`, and the Manrope 400/600/800 TTF files. No analytics, tracking pixels, or CDN.
- **Strict CSP compatible**: no inline `<style>`, no inline `<script>`, and no `style=""` attributes; the server delivers `default-src 'self'`.
- **Zero tracking storage**: no cookies. `localStorage` stores only the light/dark theme preference.
- **Self-hosted fonts**: `fonts/Manrope/` (SIL OFL 1.1; see `fonts/Manrope/OFL.txt`). The page ships English-only; the font stack retains CJK system fallbacks for mixed-script content. A legacy commercial font whose license does not permit redistribution was removed from the repository on 2026-11-27.
- **No build step**: edit `index.html` and `assets/` directly. `favicon.ico` and `apple-touch-icon.png` are pre-rendered from `img/popopx-mark.svg` (Chrome headless at 512 px, then scaled with `sips`; the ICO bundles 16/32/48/64 sizes).

## Repository layout

```
index.html                 Single-page site
assets/site.css            Styles (Manrope @font-face, light/dark theme variables)
assets/theme.js            Sets the theme before first paint (avoids flashing)
assets/site.js             Theme toggle and system preference tracking
img/popopx-mark.svg        POPOPX vector mark
favicon.ico                16/32/48/64
apple-touch-icon.png       180x180 full-bleed square
robots.txt
fonts/Manrope/             Seven TTF files plus OFL.txt
deploy/centos/deploy_centos.sh
scripts/ci/check-domains.sh                Domain compliance check (local and CI)
.github/workflows/domain-compliance.yml    CI: runs the domain compliance check on push/PR
```

## Local preview

```bash
cd popopx.domains
python3 -m http.server 8971 --bind 127.0.0.1
# Open http://127.0.0.1:8971/
```

Preview over HTTP rather than opening the file directly with `file://`: `@font-face` and CSP behavior are unreliable under the file scheme.

## Domain compliance check

Public content must never reference internal service-domain suffixes. CI runs the check on every push and pull request, and you can run it locally at any time:

```bash
./scripts/ci/check-domains.sh
```

The script also covers HTML-split and entity-encoded variants, and exits non-zero on any match.

## Deploying to CentOS

Prerequisites:

1. The A/AAAA record for `domains.popopx.chat` points to the host's public IP, and ports 80/443 are reachable from the internet (Let's Encrypt uses HTTP-01).
2. Root access (or `sudo`).
3. CentOS 7+/RHEL-compatible system with `dnf` or `yum`; the first issuance needs `certbot` (the script installs it from EPEL).

```bash
cd popopx.domains

# Read-only checks: system, tools, source, DNS, ports, existing certificates
sudo ./deploy/centos/deploy_centos.sh --check

# Build the static directory and nginx config in a temporary directory and print them; no system changes
./deploy/centos/deploy_centos.sh --dry-run

# Production deployment (--email is required for the first issuance)
sudo ./deploy/centos/deploy_centos.sh --email chat@popopx.chat --yes
```

| Option | Description |
|---|---|
| `--email <addr>` | Let's Encrypt account and expiry notifications; required for the first issuance |
| `-y`, `--yes` | Non-interactive confirmation |
| `--check` | Read-only checks; writes nothing |
| `--dry-run` | Builds the staging directory and prints the config; no system changes |
| `--source <dir>` | Site source directory; defaults to the repository root |
| `--host <name>` | Site hostname; defaults to `domains.popopx.chat` |
| `--web-root <dir>` | Web root; defaults to `/var/www/<host>` |
| `--env-file <path>` | Private node hostname config file; defaults to `/etc/popopx/domains.env` |
| `--no-certbot` | Skip certificate issuance and serve HTTP only (debugging or fronting proxy) |

### Private node hostname injection

The repository ships RFC 2606 placeholders (`smp1.example.invalid`, `bpay.example.invalid`). On the deployment host, provide the real node hostnames through environment variables or a root-owned file that never enters the repository. The values below are examples and stay on `example.invalid`:

```bash
sudo install -d -m 0755 /etc/popopx
sudo tee /etc/popopx/domains.env >/dev/null <<'EOF'
SMP_PRIMARY_HOST=smp1.example.invalid
BTCPAY_HOST=bpay.example.invalid
EOF
sudo chmod 0600 /etc/popopx/domains.env
```

Environment variables override file values:

```bash
sudo SMP_PRIMARY_HOST=smp1.example.invalid BTCPAY_HOST=bpay.example.invalid \
  ./deploy/centos/deploy_centos.sh --email chat@popopx.chat --yes
```

Use `--env-file <path>` to select another file; the default is `/etc/popopx/domains.env`. Injection happens in the staging directory only: both the `href` target and the split display markup are rewritten before `rsync`. If a variable is unset, that node keeps its placeholder and the script prints a notice. Injected values are never echoed.

What the script does:

1. Stages static files from an allowlist (`index.html`, `favicon.ico`, `apple-touch-icon.png`, `robots.txt`, `assets/`, `img/`, `fonts/Manrope/`); `README.md` and `deploy/` never enter the web root.
2. Loads optional private node hostnames from `/etc/popopx/domains.env` (or `--env-file`, or the environment) and injects them into the staged `index.html`; unset values keep the reserved placeholders and print a notice.
3. Preflight: rejects upstream brand strings, external resource loads, and inline scripts/styles in the staging directory.
4. Installs `nginx` and `rsync`, plus `certbot` when needed.
5. Syncs to the web root with `rsync --delete`, so production matches the allowlist exactly.
6. Writes the HTTP vhost first (keeping `/.well-known/acme-challenge/`), runs `nginx -t`, and reloads only on success.
7. Reuses an unexpired certificate or issues one with `certbot certonly --webroot`.
8. Writes the HTTPS vhost: HTTP-to-HTTPS redirect, `Content-Security-Policy: default-src 'self'`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, HSTS, COOP/CORP, and Permissions-Policy.
9. Rolls back to the previous config and restores service if `nginx -t` fails.
10. Restores SELinux contexts, opens 80/443 in firewalld, and verifies a 200 response and the headers with a local `curl`.

Post-deployment checks:

```bash
curl -sI https://domains.popopx.chat/ \
  | grep -iE 'strict-transport-security|content-security-policy|x-content-type-options|referrer-policy'

printf '' | openssl s_client -connect domains.popopx.chat:443 -servername domains.popopx.chat 2>/dev/null \
  | openssl x509 -noout -subject -dates -text | grep -A1 "Subject Alternative Name"

sudo certbot renew --dry-run
```

## Verification record (2026-11-27)

- `popopx.chat`, `node.popopx.chat`, `mp.popopx.chat`, and `bot.popopx.chat`: HTTPS 200; all A records resolve to the same production address (redacted in this public repository).
- Relay nodes `smp1` through `smp8` and `relay1`: all resolve; `smp1` returned HTTPS 200 with a server information page (full hostnames are redacted in this public repository).
- Payment node `bpay`: 302 to `/login`, login protected (full hostname redacted).
- `github.com/popopx-chat`: 200.
- `status.popopx.chat`: no A/AAAA/CNAME record on 2026-11-27, so the page marked it "In preparation" with no clickable entry. Re-checked 2026-12-05: the A record resolves (address redacted) and HTTPS returns 200; the page now marks it "Online".
- `domains.popopx.chat`: no A record on 2026-11-27; re-checked 2026-12-05: the A record resolves (address redacted) and HTTPS returns 200.
- `popopx.xyz`: resolves to the same IP as the main site, but its certificate SAN does not include the domain, so it is not POPOPX; the page uses it as a cautionary example.
- Certificates: `popopx.chat` is issued by Let's Encrypt with SANs `popopx.chat` and `www.popopx.chat`.

## Security reports

If you find a look-alike site or a suspicious entry point, record the full URL and a screenshot, then open an issue in the relevant repository under `github.com/popopx-chat`. This site does not handle security reports through private chat.

## License

The page code is released with this repository. The Manrope font is licensed under the SIL Open Font License 1.1; the full text is in `fonts/Manrope/OFL.txt`. It is the only font in the repository.
