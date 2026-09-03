FROM node:20-alpine

# Prisma needs OpenSSL on alpine images.
RUN apk add --no-cache openssl

WORKDIR /app

# prisma/ is copied before `npm install` because the postinstall hook runs
# `prisma generate`, which needs the schema present.
COPY package.json package-lock.json* ./
COPY prisma ./prisma
RUN npm ci

COPY tsconfig.json nest-cli.json ./
COPY src ./src
RUN npm run build

# The build is done; drop dev tooling from the runtime image. The entrypoint
# only needs `prisma` (a runtime dependency) and the compiled dist/.
RUN npm prune --omit=dev

COPY docker-entrypoint.sh ./

EXPOSE 3000

# Applies migrations, seeds once, then starts the server — see the script.
CMD ["sh", "docker-entrypoint.sh"]
