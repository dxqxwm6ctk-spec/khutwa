#!/bin/sh
set -e

# Railway substitutes an empty string for a bad variable reference rather
# than failing, so an unset DATABASE_URL shows up as "" — fail loudly here
# instead of letting Prisma emit a confusing error later.
if [ -z "$DATABASE_URL" ]; then
  echo "FATAL: DATABASE_URL is empty. Set it (Railway: \${{Postgres.DATABASE_URL}})." >&2
  exit 1
fi

# Postgres may still be accepting connections when the app container starts.
# Poll before touching Prisma, otherwise `set -e` kills us into a restart loop.
echo "Waiting for the database..."
node -e '
const net = require("net");
const url = new URL(process.env.DATABASE_URL);
const port = Number(url.port || 5432);
const host = url.hostname;
const deadline = Date.now() + 120000;
(function attempt() {
  const socket = net.connect(port, host);
  socket.on("connect", () => { socket.end(); console.log("Database is up."); process.exit(0); });
  socket.on("error", () => {
    socket.destroy();
    if (Date.now() > deadline) { console.error("Timed out waiting for the database."); process.exit(1); }
    setTimeout(attempt, 2000);
  });
})();
'

# Real migrations, not `db push` — this runs against production data.
echo "Applying migrations..."
npx prisma migrate deploy

# Idempotent: the seed no-ops when the database already has users. Runs the
# compiled JS so production doesn't need ts-node.
echo "Seeding (skipped if already seeded)..."
node dist/prisma/seed.js || echo "Seed step skipped or failed; continuing."

echo "Starting server..."
exec node dist/src/main.js
