# Stage 1: Build
FROM node:20-alpine AS builder

WORKDIR /app

# Copia package.json e package-lock.json para instalar dependências
COPY package*.json ./

# Instala dependências de produção
RUN npm install --only=production

# Copia o restante do código
COPY . .

# Stage 2: Production
FROM node:20-alpine

WORKDIR /app

# Copia as dependências instaladas do stage 'builder'
COPY --from=builder /app/node_modules ./node_modules

# Copia o código da aplicação (incluindo o index.html e o .env.example)
COPY --from=builder /app/server.js ./
COPY --from=builder /app/db.js ./
COPY --from=builder /app/script.js ./
COPY --from=builder /app/style.css ./
COPY --from=builder /app/index.html ./
COPY --from=builder /app/package.json ./


# Expõe a porta que o Express está ouvindo (3000)
EXPOSE 3000

# Comando para iniciar a aplicação
CMD ["node", "server.js"]
