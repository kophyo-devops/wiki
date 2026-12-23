import { test } from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { makeServer } from './handler.mjs';

test('routes, status codes, failure handling and metrics', async (t) => {
  let rows = 0;
  let down = false;
  const check = async () => { if (down) throw new Error('private-connection-string'); };
  const server = makeServer({
    check,
    insert: async () => String(++rows),
    stats: async () => { await check(); return { tickets: String(rows), views: 1 }; }
  }, 'candidate');
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(() => server.close());
  const get = (path, method = 'GET') =>
    fetch('http://127.0.0.1:' + server.address().port + path, { method });
  assert.equal((await get('/ready')).status, 200);
  assert.equal((await get('/api/tickets', 'POST')).status, 201);
  const summary = await (await get('/api/tickets')).json();
  assert.equal(summary.tickets, '1');
  assert.equal(summary.release, 'candidate');
  assert.equal((await get('/anything')).status, 404);
  assert.equal((await get('/api/tickets', 'DELETE')).status, 404);
  down = true;
  assert.equal((await get('/live')).status, 200);
  assert.equal((await get('/ready')).status, 503);
  const failure = await get('/api/tickets');
  assert.equal(failure.status, 503);
  assert.doesNotMatch(await failure.text(), /private-connection-string/);
  const metrics = await (await get('/metrics')).text();
  assert.match(metrics, /helpdesk_requests_total 3\n/);
  assert.match(metrics, /helpdesk_errors_total 1\n/);
});
