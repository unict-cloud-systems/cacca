# --- build stage ---
FROM node:20-alpine AS build

WORKDIR /app

COPY package.json ./
RUN npm install

COPY index.html vite.config.js ./
COPY src ./src

RUN npm run build

# --- runtime stage ---
FROM node:20-alpine

WORKDIR /app

COPY package.json ./
RUN npm install --omit=dev

COPY server.js ./
COPY --from=build /app/dist ./dist

ENV MODE=room \
    ROOM=default \
    API_URL=http://localhost:8000 \
    PORT=3000

EXPOSE 3000

CMD ["node", "server.js"]
