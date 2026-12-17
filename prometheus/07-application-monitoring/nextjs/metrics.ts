import client from 'prom-client';
const g = globalThis as typeof globalThis & { metricsRegistry?: client.Registry };
if (!g.metricsRegistry) {
  g.metricsRegistry = new client.Registry();
  client.collectDefaultMetrics({ register: g.metricsRegistry, prefix: 'nextjs_' });
}
export const registry = g.metricsRegistry;
