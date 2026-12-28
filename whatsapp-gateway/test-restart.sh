#!/usr/bin/env bash
# Usage (needs Docker, an image tagged "gateway" and Postgres on :5432): bash test-restart.sh
set -euo pipefail
KEY=$(openssl rand -base64 32)
API=http://127.0.0.1:10000/api
start() {
  # The same limits as a free Render instance.
  docker run -d --name "$1" --network host --memory 512m --memory-swap 512m -e PORT=10000 \
    -e API_MASTER_KEY="${2:-$KEY}" -e ENGINE_TYPE=baileys -e AUTO_START_SESSIONS=true \
    -e STATE_DATABASE_URL=postgresql://postgres:test@127.0.0.1:5432/postgres gateway >/dev/null
  for _ in $(seq 60); do curl -fs "$API/health" >/dev/null && return; sleep 2; done
  docker logs "$1"; echo "$1 did not start"; exit 1
}
call() { curl -fsS -H "X-API-Key: $KEY" -H 'content-type: application/json' "$@"; }
fail() { echo "FAIL: $1"; docker logs "$(docker ps -lq)" | tail -40; exit 1; }

start first
ID=$(call -X POST "$API/sessions" -d '{"name":"khutwa"}' | jq -r .id)
call -X POST "$API/sessions/$ID/start" >/dev/null || echo 'start returned an error'
for _ in $(seq 30); do STATUS=$(call "$API/sessions/$ID" | jq -r .status); [ "$STATUS" = qr_ready ] && break; sleep 2; done
echo "session status: $STATUS"
docker stats --no-stream --format 'memory: {{.MemUsage}}' first
[ "$STATUS" = qr_ready ] || fail 'no QR code'
docker exec -u openwa first sh -c 'tr "\0" "\n" < /proc/self/environ; cat /proc/[0-9]*/environ 2>/dev/null | tr "\0" "\n"' | grep -q STATE_DATABASE_URL && fail 'the gateway user can read the database URL'
docker exec first sh -c 'echo linked > /app/data/baileys/marker.json'
docker stop -t 30 first >/dev/null
docker logs first | grep '\[persist\]'

echo '--- new container, empty disk'
start second
[ "$(call "$API/sessions" | jq -r '.[] | select(.name=="khutwa") | .id')" = "$ID" ] || fail 'the session was lost'
[ "$(docker exec second cat /app/data/baileys/marker.json)" = linked ] || fail 'the device files were lost'

echo '--- the replaced instance must not overwrite newer data'
docker exec second sh -c 'echo newer > /app/data/baileys/marker.json'
docker kill second >/dev/null # no final save: only the periodic one counts
start third
docker exec third sh -c 'echo third > /app/data/baileys/marker.json'
sleep 20
docker kill third >/dev/null
start fourth
[ "$(docker exec fourth cat /app/data/baileys/marker.json)" = third ] || fail 'the periodic save did not work'
docker logs fourth | grep '\[persist\]'
echo PASS
