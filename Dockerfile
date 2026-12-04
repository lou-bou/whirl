# Whirl: Express API + the Vite-built front end, one container.
# Build the front end with dev dependencies, then ship only production dependencies (express, pg).
FROM node:22.22-trixie-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY index.html vite.config.js ./
COPY public/ public/
COPY src/ src/
RUN npm run build

FROM node:22.22-trixie-slim
ENV NODE_ENV=production
# Pick up Debian security fixes newer than the base image.
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json package-lock.json ./
# Install production deps, then remove npm/corepack: the runtime never needs them (and they carry most image CVEs).
RUN npm ci --omit=dev && npm cache clean --force \
 && rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
           /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /root/.npm
COPY server/ server/
COPY --from=build /app/dist/ dist/
USER node
CMD ["node", "server/index.js"]
