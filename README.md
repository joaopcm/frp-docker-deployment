# frp Server for Coolify

Docker deployment of [frp](https://github.com/fatedier/frp) server with environment variable support.

## Environment Variables

| Variable | Description |
|----------|-------------|
| `FRP_TOKEN` | Auth token (must match client) |
| `DASHBOARD_USER` | Dashboard login username |
| `DASHBOARD_PWD` | Dashboard login password |

## Ports

| Port | Purpose |
|------|---------|
| 7000 | Client connections (TCP) |
| 7500 | Dashboard (HTTP) |
| 8080 | HTTP vhost routing |

## Coolify Setup

1. New app → Git repository → this repo
2. Set environment variables above
3. **Domains field:**
   ```
   https://dashboard.frp.yourdomain.com:7500,https://app1.frp.yourdomain.com:8080,https://app2.frp.yourdomain.com:8080
   ```
   Note: `:port` specifies the container port Traefik routes to, not the external port.
4. **Port Mappings:**
   ```
   7000:7000
   ```
   Only port 7000 needs direct exposure. Dashboard and apps go through Traefik via domains.

## Cloudflare DNS

Cloudflare free plan doesn't proxy wildcard records. Add each subdomain explicitly:

| Type | Name | Content | Proxy |
|------|------|---------|-------|
| A | `frp` | VPS IP | DNS only (gray) |
| A | `dashboard.frp` | VPS IP | Proxied (orange) |
| A | `app1.frp` | VPS IP | Proxied (orange) |
| A | `app2.frp` | VPS IP | Proxied (orange) |

**SSL/TLS settings:** Set mode to **Flexible** (SSL/TLS → Overview).

## Firewall

Only open port `7000` on VPS. Cloudflare/Traefik handle 80/443.

## Client Config

Create `frpc.toml` on your local machine:

```toml
serverAddr = "frp.yourdomain.com"
serverPort = 7000

auth.method = "token"
auth.token = "your-FRP_TOKEN-value"

[[proxies]]
name = "app1"
type = "http"
localPort = 3000
customDomains = ["app1.frp.yourdomain.com"]
```

Run: `frpc -c frpc.toml`

Your local `:3000` becomes `https://app1.frp.yourdomain.com`.

## Adding New Subdomains

1. Add A record in Cloudflare (proxied)
2. Add to Coolify domains field: `https://newapp.frp.yourdomain.com:8080`
3. Redeploy

## Local Test

```bash
docker build -t frps-test .
docker run -e FRP_TOKEN=test -e DASHBOARD_USER=admin -e DASHBOARD_PWD=secret \
  -p 7000:7000 -p 7500:7500 -p 8080:8080 frps-test
```

Dashboard: `http://localhost:7500`

## Troubleshooting

**SSL errors in browser (ERR_SSL_VERSION_OR_CIPHER_MISMATCH):**
- Check Cloudflare SSL mode is set to Flexible
- Clear browser HSTS cache: `chrome://net-internals/#hsts` → Delete domain
