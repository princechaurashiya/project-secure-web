# Secure Web Server

Hardened Nginx web server on Ubuntu 24.04 (ARM64), built as my Stage 1 DevOps project.

## What it does

- Nginx serving a custom page over **HTTPS** (self-signed certificate)
- **HTTP to HTTPS** 301 redirect
- **SSH hardening**: key-only login, root login disabled
- **UFW firewall**: only ports 22, 80 and 443 open
- **Health check** script (nginx, HTTPS, disk) run by cron every 5 minutes
- **Backup** script (nginx config + web root) run daily, 7-day retention

## Files

| File | Purpose |
|---|---|
| `healthcheck.sh` | Checks nginx, HTTPS status and disk usage; logs the result and exits with code 1 on failure |
| `backup.sh` | Tars the nginx config and web root, deletes backups older than 7 days |
| `nginx-default.conf` | Nginx site config (HTTP redirect + HTTPS server) |

## Setup

1. Install nginx: `sudo apt install nginx`
2. Generate a self-signed certificate:
   ```bash
   sudo mkdir -p /etc/nginx/ssl
   sudo openssl req -x509 -newkey rsa:2048 -nodes \
     -keyout /etc/nginx/ssl/site.key -out /etc/nginx/ssl/site.crt \
     -days 365 -subj "/CN=mysite.test"
   sudo chmod 600 /etc/nginx/ssl/site.key
   ```
3. Copy the config and reload:
   ```bash
   sudo cp nginx-default.conf /etc/nginx/sites-available/default
   sudo nginx -t && sudo systemctl reload nginx
   ```
4. Configure the firewall (allow SSH first):
   ```bash
   sudo ufw allow 22/tcp
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw enable
   ```
5. Add cron jobs (`crontab -e`):
   ```
   */5 * * * * /path/to/healthcheck.sh
   0 2 * * * /path/to/backup.sh
   ```

## Verify

```bash
curl -I http://localhost          # 301 redirect to https
curl -kI https://localhost        # 200 OK (-k because the cert is self-signed)
./healthcheck.sh; echo $?         # 0 when everything is healthy
```

## What I learned

Linux administration, systemd, networking (TCP/IP, DNS, TLS), shell scripting, firewalls, cron and Git.
