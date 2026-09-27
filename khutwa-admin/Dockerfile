# Khutwa admin dashboard: a static single-page app, built once and served by
# nginx. Railway builds this (see railway.json); any Docker host works too.

FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
# The API's public URL is baked into the bundle at build time,
# e.g. https://khutwa-api.up.railway.app (no trailing slash).
ARG VITE_API_URL
ENV VITE_API_URL=$VITE_API_URL
RUN test -n "$VITE_API_URL" || (echo "FATAL: set VITE_API_URL to the API's public URL" >&2 && exit 1)
RUN npm run build

FROM nginx:1.27-alpine
# The official image renders /etc/nginx/templates/*.template with the
# environment at start-up, so the server listens on the platform's $PORT.
ENV PORT=80
COPY deploy/nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist /usr/share/nginx/html
