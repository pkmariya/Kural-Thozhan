# ---------- Stage 1: build the Flutter web app ----------
# Community-maintained Flutter image (has the Flutter SDK + Dart preinstalled).
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

# Cache dependencies first for faster rebuilds.
COPY pubspec.yaml pubspec.lock* ./
RUN flutter pub get

# Copy the rest of the project and build the release web bundle.
COPY . .
RUN flutter build web --release

# ---------- Stage 2: serve the static build with nginx ----------
FROM nginx:1.27-alpine

# Replace the default server block with our SPA-aware template.
RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/templates/default.conf.template

# Static build output.
COPY --from=build /app/build/web /usr/share/nginx/html

# Ensure nginx's worker user can read every file and traverse every directory.
# (Flutter's build can create asset subdirs without world read/execute bits,
# which otherwise causes 403s on anything under /assets/.)
RUN chmod -R a+rX /usr/share/nginx/html

# Cloud Run provides PORT (defaults to 8080); the nginx image's entrypoint
# runs envsubst on the template above using this value.
ENV PORT=8080
EXPOSE 8080

# Default nginx image CMD already starts the server; keep it explicit.
CMD ["nginx", "-g", "daemon off;"]
