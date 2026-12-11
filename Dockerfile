
# Image de l'application ESNL-CAD

# Étape 1 : exécuter les tests avec Node.js
FROM node:24-alpine AS tests

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm test

# Étape 2 : image finale Nginx non privilégiée
FROM nginxinc/nginx-unprivileged:1.30-alpine

# Mise à jour des paquets Alpine pour corriger les vulnérabilités
USER root
RUN apk upgrade --no-cache

# Copie du site depuis l'étape de tests
COPY --from=tests /app/src/ /usr/share/nginx/html/

# Utilisateur non privilégié
USER 101

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
