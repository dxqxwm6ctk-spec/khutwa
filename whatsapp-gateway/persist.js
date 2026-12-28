/**
 * Keeps the gateway's data folder (the linked WhatsApp device, sessions, API
 * keys) in Postgres, so a restart on a host without a persistent disk does not
 * mean scanning the QR code again.
 *
 *   start    → restore the last snapshot, then run the gateway
 *   running  → save a new snapshot shortly after anything changes
 *   SIGTERM  → stop the gateway, save once more, exit
 *
 * Snapshots are encrypted with a key derived from API_MASTER_KEY: whoever holds
 * these files can use the WhatsApp account. The gateway itself never sees the
 * database URL — it is removed from its environment, and this process runs as
 * root while the gateway runs as an unprivileged user.
 */
const { spawn, execFileSync } = require('child_process');
const crypto = require('crypto');
const fs = require('fs');
const os = require('os');
const path = require('path');

const DATA = process.env.STATE_DIR || '/app/data';
const URL = process.env.STATE_DATABASE_URL;
const SECRET = process.env.API_MASTER_KEY;
const SAVE_EVERY_MS = Number(process.env.STATE_SAVE_EVERY_MS || 15000);
const MAX_BYTES = 50 * 1024 * 1024;
const SKIP = new Set(['media']); // received files: large, and not needed to stay linked
const OWNER = crypto.randomUUID();

const log = (message) => console.log(`[persist] ${message}`);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

if (!URL || !SECRET) {
  console.error('[persist] STATE_DATABASE_URL and API_MASTER_KEY are required');
  process.exit(1);
}
const { Pool } = require(require.resolve('pg', { paths: [process.cwd(), '/app'] }));
const pool = new Pool({ connectionString: URL, max: 1, connectionTimeoutMillis: 10000 });
pool.on('error', (e) => log(`database connection lost: ${e.message}`));

function encrypt(plain) {
  const salt = crypto.randomBytes(16);
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv('aes-256-gcm', crypto.scryptSync(SECRET, salt, 32), iv);
  const body = Buffer.concat([cipher.update(plain), cipher.final()]);
  return Buffer.concat([salt, iv, cipher.getAuthTag(), body]);
}

function decrypt(data) {
  const key = crypto.scryptSync(SECRET, data.subarray(0, 16), 32);
  const decipher = crypto.createDecipheriv('aes-256-gcm', key, data.subarray(16, 28));
  decipher.setAuthTag(data.subarray(28, 44));
  return Buffer.concat([decipher.update(data.subarray(44)), decipher.final()]);
}

/** Every file worth keeping, relative to DATA. */
function files(dir = '') {
  const found = [];
  for (const entry of fs.readdirSync(path.join(DATA, dir), { withFileTypes: true })) {
    const rel = path.join(dir, entry.name);
    if (!dir && SKIP.has(entry.name)) continue;
    if (entry.isDirectory()) found.push(...files(rel));
    else if (entry.isFile() && !/\.sqlite-(journal|wal|shm)$/.test(entry.name)) found.push(rel);
  }
  return found;
}

function fingerprint() {
  const hash = crypto.createHash('sha256');
  for (const rel of files().sort()) {
    const stat = fs.statSync(path.join(DATA, rel), { throwIfNoEntry: false });
    if (stat) hash.update(`${rel}:${stat.size}:${stat.mtimeMs}\n`);
  }
  return hash.digest('hex');
}

function pack() {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'state-'));
  try {
    const root = path.join(tmp, 'data');
    fs.mkdirSync(root);
    for (const rel of files()) {
      const from = path.join(DATA, rel);
      const to = path.join(root, rel);
      fs.mkdirSync(path.dirname(to), { recursive: true });
      // A live SQLite file can't be copied safely; .backup takes a consistent copy.
      if (rel.endsWith('.sqlite')) execFileSync('sqlite3', ['-cmd', '.timeout 5000', from, `.backup '${to}'`]);
      else if (fs.existsSync(from)) fs.copyFileSync(from, to);
    }
    return execFileSync('tar', ['-czf', '-', '-C', root, '.'], { maxBuffer: 4 * MAX_BYTES });
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
}

/** Claims the snapshot for this process and unpacks it. */
async function restore() {
  await pool.query('CREATE SCHEMA IF NOT EXISTS whatsapp_gateway');
  await pool.query(
    'CREATE TABLE IF NOT EXISTS whatsapp_gateway.state (id int PRIMARY KEY, owner text NOT NULL, data bytea, "savedAt" timestamptz)',
  );
  const { rows } = await pool.query(
    `INSERT INTO whatsapp_gateway.state (id, owner) VALUES (1, $1)
     ON CONFLICT (id) DO UPDATE SET owner = EXCLUDED.owner RETURNING data, "savedAt"`,
    [OWNER],
  );
  if (!rows[0].data) return log('no saved data yet — link the device from the dashboard');
  let archive;
  try {
    archive = decrypt(rows[0].data);
  } catch {
    return log('the saved data was made with another API_MASTER_KEY — starting empty');
  }
  fs.mkdirSync(DATA, { recursive: true });
  execFileSync('tar', ['-xzf', '-', '-C', DATA], { input: archive });
  log(`restored the data saved at ${rows[0].savedAt.toISOString()}`);
}

let saved = '';
let replaced = false;
async function save() {
  if (replaced) return;
  const current = fingerprint();
  if (current === saved) return;
  const data = encrypt(pack());
  if (data.length > MAX_BYTES) return log(`not saved: ${data.length} bytes is over the limit`);
  // Only the newest instance may write: during a redeploy the old one is still
  // running, and its older data must not replace what the new one saved.
  const { rowCount } = await pool.query(
    'UPDATE whatsapp_gateway.state SET data = $1, "savedAt" = now() WHERE id = 1 AND owner = $2',
    [data, OWNER],
  );
  if (!rowCount) {
    replaced = true;
    return log('another instance took over — no longer saving');
  }
  saved = current;
  log(`saved ${Math.round(data.length / 1024)} KB`);
}
const trySave = () => save().catch((e) => log(`save failed: ${e.message}`));

async function main() {
  // Never start on an empty folder because the database was briefly away: that
  // would replace a good snapshot with an unlinked one.
  for (let attempt = 1; ; attempt++) {
    try {
      await restore();
      break;
    } catch (e) {
      log(`restore failed (${attempt}): ${e.message}`);
      if (attempt === 6) process.exit(1);
      await sleep(5000);
    }
  }

  const env = { ...process.env };
  for (const key of Object.keys(env)) if (key.startsWith('STATE_')) delete env[key];
  const [command, ...args] = process.argv.slice(2);
  const child = spawn(command, args, { stdio: 'inherit', env });
  const exited = new Promise((resolve) => {
    child.on('exit', (code) => resolve(code ?? 1));
    child.on('error', (e) => {
      log(`could not start the gateway: ${e.message}`);
      resolve(1);
    });
  });

  let stopping = false;
  for (const signal of ['SIGTERM', 'SIGINT']) {
    process.on(signal, () => {
      stopping = true;
      child.kill('SIGTERM');
    });
  }

  let running = true;
  const code = exited.then((c) => ((running = false), c));
  while (running) {
    await Promise.race([code, sleep(SAVE_EVERY_MS)]);
    if (running && !stopping) await trySave();
  }
  await trySave();
  await pool.end().catch(() => {});
  process.exit(stopping ? 0 : await code);
}
main();
