# Web build of the printer-testing Expo app, exported as static files and served by unprivileged nginx
# on :8080. Phone builds still use Expo/EAS; this is the browser version for local testing.
# EXPO_PUBLIC_* values are inlined at export time; compose passes local-stack defaults.
# Needs the vendor/pos-ui-shared submodule (make up runs `git submodule update --init`).
FROM docker.io/library/node:22-bookworm-slim AS build
RUN npm install -g bun@1.4.1 >/dev/null
WORKDIR /app
COPY . .
RUN bun install --frozen-lockfile
ARG APP_DIR=apps/printer-testing
ARG EXPO_PUBLIC_API_ENVIRONMENT=local
ARG EXPO_PUBLIC_POS_API_URL
ARG EXPO_PUBLIC_POS_BASE_URL
ARG EXPO_PUBLIC_AUTH_API_URL
ENV EXPO_PUBLIC_API_ENVIRONMENT=$EXPO_PUBLIC_API_ENVIRONMENT \
    EXPO_PUBLIC_POS_API_URL=$EXPO_PUBLIC_POS_API_URL \
    EXPO_PUBLIC_POS_BASE_URL=$EXPO_PUBLIC_POS_BASE_URL \
    EXPO_PUBLIC_AUTH_API_URL=$EXPO_PUBLIC_AUTH_API_URL \
    EXPO_NO_TELEMETRY=1 CI=1
RUN cd "$APP_DIR" && bun x expo export --platform web --output-dir /out

FROM docker.io/nginxinc/nginx-unprivileged:1.27-alpine
COPY container/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /out /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=5 CMD wget -qO- http://127.0.0.1:8080/ >/dev/null || exit 1
