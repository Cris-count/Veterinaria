#
# Build stage (Node.js + instalación y Prisma generate)
#
FROM node:21-alpine AS build

WORKDIR /app

# Copia archivos de dependencias
COPY package.json package-lock.json ./

# Instala todas las dependencias (incluye prisma para generar el cliente)
RUN npm ci

# Copia schema de Prisma y genera el cliente
COPY prisma ./prisma
RUN npx prisma generate

# Copia el código de la aplicación
COPY . .

# Deja solo dependencias de producción para la imagen final
RUN npm prune --omit=dev

#
# Stage de producción (solo runtime)
#
FROM node:21-alpine

WORKDIR /app

# Usuario no root
RUN addgroup -g 1001 -S nodejs && adduser -S nodejs -u 1001

# Copia dependencias de producción y cliente Prisma generado desde build
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/package.json ./
COPY --from=build /app/prisma ./prisma

# Copia código de la app
COPY --from=build /app/index.js ./
COPY --from=build /app/src ./src

# Permisos
RUN chown -R nodejs:nodejs /app
USER nodejs

# Puerto por defecto (ajústalo si usas otro en .env)
EXPOSE 3000

# La URL de la base de datos se pasa por variable de entorno al ejecutar el contenedor
ENV NODE_ENV=production

CMD ["node", "index.js"]
