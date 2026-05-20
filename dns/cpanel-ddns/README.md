# cpanel-ddns

> Lightweight Dynamic DNS updater for cPanel DNS zones using the official cPanel API.

Keeps your DNS A record in sync with your home IP — ideal for homelabs and self-hosted services behind a dynamic ISP connection.

---

## How it works

1. Fetches your current public IP via [ipify.org](https://api.ipify.org)
2. Reads the existing A record from your cPanel DNS zone
3. Updates the record only if the IP has changed

---

## Requirements

| Tool | Purpose |
|------|---------|
| `bash` | Script runtime |
| `curl` | HTTP requests |
| `jq` | JSON parsing |

---

## Setup

```bash
# Clone the repo
git clone https://github.com/pdrlmfr/homelab-scripts.git
cd homelab-scripts/dns/cpanel-ddns

# Configure
cp .env.example .env
nano .env

# Make executable
chmod +x cpanel-ddns-updater.sh

# Run manually
./cpanel-ddns-updater.sh
```

### Configuration (`.env`)

```bash
API_USER="your-cpanel-user"
API_TOKEN="your-cpanel-api-token"

DOMAIN="example.com"
SUBDOMAIN="home"           # Results in home.example.com

CPANEL_URL="https://example.com:2083"
```

> Get your API token from cPanel → **Security** → **Manage API Tokens**

---

## Cron

Run every hour and log output:

```cron
0 * * * * cd /path/to/homelab-scripts/dns/cpanel-ddns && ./cpanel-ddns-updater.sh >> /var/log/cpanel-ddns.log 2>&1
```

---

## Output example

```
[+] Getting current public IP...
[+] Current machine IP: 203.0.113.42
[+] Looking up DNS record...
[+] Current DNS IP: 203.0.113.10
[+] Updating DNS...
[+] DNS updated successfully to 203.0.113.42
```
