import { createServer } from 'node:http';
import { hostname } from 'node:os';

export function makeServer(store, release = 'lab') {
  let requests = 0;
  let failures = 0;
  const server = createServer(async (req, res) => {
    const route = req.method + ' ' + req.url;
    function reply(status, data, type = 'application/json') {
      res.writeHead(status, { 'Content-Type': type, 'Cache-Control': 'no-store' });
      res.end(typeof data === 'string' ? data : JSON.stringify(data));
    }
    if (route === 'GET /live') return reply(200, { live: true });
    if (route === 'GET /metrics') {
      const lines = [
        '# TYPE helpdesk_requests_total counter',
        'helpdesk_requests_total ' + requests,
        '# TYPE helpdesk_errors_total counter',
        'helpdesk_errors_total ' + failures,
        ''
      ];
      return reply(200, lines.join('\n'), 'text/plain; version=0.0.4; charset=utf-8');
    }
    const ready = route === 'GET /ready';
    if (!ready && route !== 'POST /api/tickets' && route !== 'GET /api/tickets') {
      return reply(404, { error: 'not found' });
    }
    if (!ready) requests++;
    try {
      if (ready) {
        await store.check();
        return reply(200, { ready: true, release });
      }
      if (req.method === 'POST') {
        const id = await store.insert();
        return reply(201, { id });
      }
      return reply(200, { ...await store.stats(), instance: hostname(), release });
    } catch (error) {
      if (!ready) failures++;
      console.error(JSON.stringify({ route, code: error.code || 'dependency_error' }));
      return reply(503, { error: 'dependency unavailable' });
    }
  });
  server.requestTimeout = 10000;
  return server;
}
