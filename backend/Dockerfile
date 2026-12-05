FROM node:22-bookworm-slim
WORKDIR /app
COPY backend/package.json backend/package-lock.json ./backend/
WORKDIR /app/backend
RUN npm ci
WORKDIR /app
COPY shared ./shared
COPY backend ./backend
WORKDIR /app/backend
ENV PORT=4000
EXPOSE 4000
CMD ["npx", "tsx", "src/index.ts"]
