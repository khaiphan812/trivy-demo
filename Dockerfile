# NEW version: small, up-to-date base image, runs as a normal user

# Node 24 on Alpine Linux: small and still supported
FROM node:24-alpine

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm install

COPY index.js config.js ./

# Run as the normal "node" user, not as root
USER node
CMD ["node", "index.js"]
