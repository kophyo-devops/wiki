FROM node:24-bookworm-slim AS check
WORKDIR /src
COPY server.mjs .
RUN node --check server.mjs

FROM node:24-bookworm-slim
WORKDIR /app
COPY --from=check --chown=node:node /src/server.mjs .
USER node
EXPOSE 3000
HEALTHCHECK --interval=5s --timeout=3s --retries=3 CMD ["node", "-e", "fetch('http://127.0.0.1:3000/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"]
CMD ["node", "server.mjs"]
