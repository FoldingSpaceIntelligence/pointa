ARG NODE_IMAGE=node:22-alpine
FROM ${NODE_IMAGE}

WORKDIR /app

ARG NPM_REGISTRY=https://registry.npmjs.org

COPY package.json package-lock.json* ./
RUN npm config set registry "${NPM_REGISTRY}" && npm install --omit=dev

COPY src ./src

EXPOSE 8080
CMD ["node", "src/server.js"]
