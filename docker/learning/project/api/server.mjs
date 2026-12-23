import { readFileSync } from 'node:fs';
import pg from 'pg';
import { createClient } from 'redis';
import { makeServer } from './handler.mjs';

const db = new pg.Pool({
  password: readFileSync('/run/secrets/db_app', 'utf8').trim(),
  max: 5, connectionTimeoutMillis: 2000, statement_timeout: 2500,
  query_timeout: 3500, idleTimeoutMillis: 15000
});
db.on('error', () => console.error('PostgreSQL idle connection closed'));
const cache = createClient({
  url: 'redis://cache:6379',
  socket: { connectTimeout: 2000 },
  disableOfflineQueue: true
});
cache.on('error', () => console.error('Redis connection unavailable'));
cache.connect().catch(() => console.error('Redis initial connection failed'));

async function bounded(promise) {
  let timeout;
  try {
    return await Promise.race([promise, new Promise((_, reject) => {
      timeout = setTimeout(() => reject(new Error('timeout')), 2500);
    })]);
  } finally {
    clearTimeout(timeout);
  }
}
const store = {
  async check() {
    await Promise.all([db.query('SELECT id FROM public.tickets LIMIT 1'), bounded(cache.ping())]);
  },
  async stats() {
    const result = await db.query('SELECT count(*) FROM public.tickets');
    const views = await bounded(cache.incr('page-views'));
    return { tickets: result.rows[0].count, views };
  },
  async insert() {
    const result = await db.query('INSERT INTO public.tickets DEFAULT VALUES RETURNING id');
    return result.rows[0].id;
  }
};
const server = makeServer(store, process.env.RELEASE);
server.listen(3000, '0.0.0.0');
process.once('SIGTERM', () => {
  const deadline = setTimeout(() => process.exit(1), 9000);
  deadline.unref();
  server.close(async () => {
    if (cache.isOpen) cache.destroy();
    await db.end();
    process.exit(0);
  });
});
