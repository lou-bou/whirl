# Whirl: Express API + the Vite-built front end, one container.
# Build the front end with dev dependencies, then ship only production dependencies.
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY index.html vite.config.js ./
COPY public/ public/
COPY src/ src/
RUN npm run build

FROM node:22-bookworm-slim
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY server/ server/
COPY --from=build /app/dist/ dist/
USER node
CMD ["node", "server/index.js"]
