# Listom: one small Node.js process, no dependency to install.
FROM node:22-alpine

ENV NODE_ENV=production \
    PORT=6104 \
    DATA_DIR=/data

# npm, npx, corepack et yarn ne servent pas à l'exécution : ils embarquent leurs propres
# dépendances (cross-spawn 7.0.6, CVE-2026-137199…) que les scanners d'images signalent.
RUN rm -rf /usr/local/lib/node_modules /opt/yarn-* \
    /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /usr/local/bin/yarn /usr/local/bin/yarnpkg
WORKDIR /app
COPY package.json ./
COPY server ./server
COPY public ./public

# Lists, photos and the session key live in /data (a volume): keep it to
# keep everything across updates.
RUN mkdir -p /data && chown node:node /data
USER node
VOLUME ["/data"]

EXPOSE 6104
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- "http://127.0.0.1:${PORT}/api/health" > /dev/null || exit 1

CMD ["node", "server/index.js"]
