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
| 7000 | Client connections |
| 7500 | Dashboard |
| 8080 | HTTP vhost routing |

## Coolify Setup

1. New app → Git repository → this repo
2. Set environment variables above
3. Expose ports: `7000`, `8080`, `7500`
4. Configure wildcard DNS: `*.frp.yourdomain.com` → VPS IP
5. Open firewall: `7000`, `8080`, `7500`

## Client Config

Create `frpc.toml` on your local machine:

```toml
serverAddr = "frp.yourdomain.com"
serverPort = 7000

auth.method = "token"
auth.token = "your-FRP_TOKEN-value"

[[proxies]]
name = "my-webapp"
type = "http"
localPort = 3000
customDomains = ["myapp.frp.yourdomain.com"]
```

Run: `frpc -c frpc.toml`

Your local `:3000` becomes `https://myapp.frp.yourdomain.com`.

## Local Test

```bash
docker build -t frps-test .
docker run -e FRP_TOKEN=test -e DASHBOARD_USER=admin -e DASHBOARD_PWD=secret \
  -p 7000:7000 -p 7500:7500 -p 8080:8080 frps-test
```

Dashboard: `http://localhost:7500`
