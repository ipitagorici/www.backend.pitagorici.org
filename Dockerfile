FROM node:22-slim AS base
WORKDIR /app
RUN chown node:node /app

# Install dependencies (including devDependencies for tsx runtime)
FROM base AS deps
COPY package.json package-lock.json ./
RUN npm ci

# Production image
FROM base AS runner
ENV NODE_ENV=production

# Run as non-root user provided by the node image
USER node

COPY --from=deps --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node package.json tsconfig.json ./
COPY --chown=node:node src ./src
COPY --chown=node:node storage ./storage

# Default port (overridable via PORT env var)
EXPOSE 3000

CMD ["node_modules/.bin/tsx", "src/presentation/entrypoint.ts"]
