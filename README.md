# Docker Logs in Grafana (Loki + Fluent Bit)

Collects all Docker container logs and shows them in Grafana with a container dropdown filter.

**Stack:** Fluent Bit → Loki → Grafana

---

## Deploy on a New Server

### Step 1 — Copy this folder to the server

```bash
scp -r ./grafana ubuntu@YOUR_SERVER_IP:~/docker-logs-stack
```

Or clone your repo directly on the server:

```bash
git clone YOUR_REPO_URL ~/docker-logs-stack
```

---

### Step 2 — SSH into the server

```bash
ssh ubuntu@YOUR_SERVER_IP
cd ~/docker-logs-stack
```

---

### Step 3 — Create the container name map

```bash
cp fluent-bit/container_map.txt.example fluent-bit/container_map.txt
bash scripts/refresh_container_map.sh ~/docker-logs-stack
```

---

### Step 4 — Start the stack

```bash
docker-compose up -d
```

Services that will run:
- `logs-loki` — log storage
- `logs-fluent-bit` — log collector
- `logs-grafana` — dashboard UI on port `3000`

---

### Step 5 — Set up a reverse proxy (Nginx / Caddy)

Point your domain (e.g. `grafana.yourserver.makebell.com`) to port `3000` on the server.

---

### Step 6 — Import the dashboard

From your **local machine**, run:

```bash
GRAFANA_URL='https://grafana.yourserver.makebell.com'
USER='admin'
PASS='Mb2Grafana@2026'

curl -sS -u "$USER:$PASS" \
  -H 'Content-Type: application/json' \
  -X POST "$GRAFANA_URL/api/dashboards/db" \
  --data-binary @docker-dashboard-enhanced-overwrite.json
```

Replace `GRAFANA_URL` with the actual URL for that server.


## Keep Container Names Fresh

Run this whenever containers are added or removed:

```bash
cd ~/docker-logs-stack
bash scripts/refresh_container_map.sh ~/docker-logs-stack
docker-compose restart fluent-bit
```

Optional — auto-refresh every minute via cron:

```bash
* * * * * cd ~/docker-logs-stack && bash scripts/refresh_container_map.sh ~/docker-logs-stack >/tmp/container-map-refresh.log 2>&1
```


## Notes

- Fluent Bit uses `Remove_Keys` to strip metadata so only the message text is sent to Loki.
- Dashboard default time range: **last 5 minutes**.
- Container label is used for filtering — map file must stay up to date.

