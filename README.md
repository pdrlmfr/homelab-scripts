# homelab-scripts

> A collection of scripts for homelab automation — DNS management, backups, monitoring, and more.

---

## Scripts

### DNS

| Script | Description |
|--------|-------------|
| [dns/cpanel-ddns](dns/cpanel-ddns/) | Dynamic DNS updater for cPanel zones — keeps an A record in sync with your public IP |

---

## Structure

Scripts are grouped by category. Each script lives in its own subdirectory with a `README.md` and a `.env.example` for configuration.

```
homelab-scripts/
├── dns/
│   └── cpanel-ddns/
├── backup/          (coming soon)
├── monitoring/      (coming soon)
└── network/         (coming soon)
```

---

## Conventions

- Secrets go in `.env` (gitignored) — never hardcoded
- Each script is idempotent and safe to run on a cron schedule
- Run scripts from their own directory or use the `cd` pattern in cron entries

---

## Requirements

Most scripts require `bash`, `curl`, and `jq`. Individual requirements are listed in each script's README.
