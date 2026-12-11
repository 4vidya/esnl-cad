# Image de l'application ESNL-CAD
# Construction en deux étapes : les tests, puis le serveur web.

# Étape 1 : exécuter les tests avec Node.js
FROM node:24-alpine AS tests
WORKDIR /app

# Installer les dépendances
COPY package.json package-lock.json ./
RUN npm ci

# Copier le projet et exécuter les tests
COPY . .
RUN npm test

# Étape 2 : image finale avec Nginx non privilégié
FROM nginxinc/nginx-unprivileged:1.30-alpine

# Copier uniquement le site depuis l'étape de tests
COPY --from=tests /app/src/ /usr/share/nginx/html/

# Utilisateur sans privilèges (UID 101)
USER 101

EXPOSE 8080

# Vérifier que la page d'accueil répond
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
