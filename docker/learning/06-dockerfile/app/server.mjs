import { createServer } from 'node:http';

const server = createServer((req, res) => {
  const ok = req.url === '/' || req.url === '/health';
  res.writeHead(ok ? 200 : 404, { 'Content-Type': 'text/plain' });
  res.end(ok ? 'Docker lab v1\n' : 'Not found\n');
});
server.listen(3000, '0.0.0.0');
process.on('SIGTERM', () => server.close());
