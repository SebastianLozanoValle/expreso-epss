# Imagen de DESARROLLO (no es la de producción). El .dockerignore deja fuera los .env.
FROM node:22-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
