FROM oven/bun:latest AS base

WORKDIR /app
COPY . .

# docker-compose: -> target prod
FROM base AS production
WORKDIR /app
COPY --from=base /app .
EXPOSE 8080
CMD ["bun", "run", "index.ts"]

# docker-compose: -> target test
FROM base AS test
WORKDIR /app
COPY --from=base /app .
CMD ["bun", "test", "server.test.ts"]
