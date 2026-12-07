
# ---------- Stage 1: builder ----------
FROM node:22-slim AS builder
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY tsconfig.json ./
COPY server.ts ./
COPY app.ts ./
COPY src ./src
COPY scripts ./scripts

RUN npm run build

# ---------- Stage 2: runtime ----------
FROM node:22-slim AS runtime
WORKDIR /app

RUN apt-get update \
  && apt-get install -y --no-install-recommends postgresql-client \
  && rm -rf /var/lib/apt/lists/*

COPY package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/dist ./dist
COPY db ./db

RUN mkdir -p logs && chown -R node:node /app

USER node
CMD ["node", "dist/server.js"]