# Khutwa API

NestJS + Prisma + PostgreSQL backend for the Khutwa app and admin
dashboard. Copy `.env.example` to `.env` for local development.

```sh
docker compose up -d        # Postgres on :5433
npm ci
npx prisma migrate deploy
npm run seed                # demo users; log in with OTP_MASTER_CODE outside production
npm run start:dev
```

## Tests

End-to-end tests boot the whole app against a real database. They wipe
booking data between runs, so they only run when the database name
contains `test`:

```sh
createdb khutwa_test   # or any database whose name contains "test"
export DATABASE_URL="postgresql://khutwa:khutwa_dev@localhost:5433/khutwa_test?schema=public"
export JWT_SECRET=test OTP_MASTER_CODE=123456 NODE_ENV=test
npx prisma migrate deploy && npm run seed
npm run test:e2e
```

CI (`.github/workflows/ci.yml`) runs the same steps, and also fails if
`schema.prisma` has changes without a migration.
