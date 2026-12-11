# Image de l'application ESNL-CAD

# Étape 1 : exécuter les tests avec Node.js
FROM node:24-alpine AS tests

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm test

# Étape 2 : image Nginx non privilégiée mise à jour
FROM nginx/nginx-unprivileged:1.30.9-alpine

# Mise à jour des paquets Alpine pour corriger les vulnérabilités
# Mise à jour des paquets Alpine avec les droits administrateur
USER root
RUN apk upgrade --no-cache

# Retour à l'utilisateur non privilégié
USER 101

# Copie du site depuis l'étape de tests
COPY --from=tests /app/src/ /usr/share/nginx/html/

# Utilisateur sans privilèges
USER 101

EXPOSE 8080

# Vérification de santé du serveur
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
