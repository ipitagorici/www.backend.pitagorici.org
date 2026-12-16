FROM node:22-slim AS base
WORKDIR /app

# Install dependencies (including devDependencies for tsx runtime)
FROM base AS deps
COPY package.json package-lock.json ./
RUN npm ci

# Production image
FROM base AS runner
ENV NODE_ENV=production

COPY --from=deps /app/node_modules ./node_modules
COPY package.json tsconfig.json ./
COPY src ./src
COPY storage ./storage

# Default port (overridable via PORT env var)
EXPOSE 3000

# Initialize the database on first run (when missing/empty), then start the API
CMD ["sh", "-c", "if [ ! -s storage/database.db ]; then node_modules/.bin/tsx storage/seed.ts; fi && exec node_modules/.bin/tsx src/presentation/entrypoint.ts"]
