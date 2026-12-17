# Lab only. Pin a supported image digest and dependency lockfile for production.
FROM node:24-bookworm-slim
WORKDIR /app
COPY server.mjs ./
RUN npm init -y && npm install --omit=dev express prom-client
USER node
EXPOSE 4000
CMD ["node","server.mjs"]
