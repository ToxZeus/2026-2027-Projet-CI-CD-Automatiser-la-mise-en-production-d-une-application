FROM node:24-alpine AS build

RUN npm install -g pnpm@12.8.1

WORKDIR /app

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY services/front/package.json services/front/
RUN pnpm install --frozen-lockfile

COPY . .
ARG APP_VERSION
ENV VITE_APP_VERSION=$APP_VERSION
RUN pnpm --filter front run build

FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/services/front/dist /usr/share/nginx/html

EXPOSE 80