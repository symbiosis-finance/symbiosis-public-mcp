FROM node:22.24.0-alpine3.24@sha256:c61d3350ca158f233d0089b94230c2225bbad04cf25d7c7b9f7dd1a113ff8a75 AS builder
RUN apk add --no-cache 'ca-certificates>=20261020-r0'
WORKDIR /app
COPY package*.json ./
RUN npm ci --production=false
COPY tsconfig.json ./
COPY src ./src
COPY scripts ./scripts
COPY SKILL.md ./
RUN npm run build

FROM node:22.24.0-alpine3.24@sha256:c61d3350ca158f233d0089b94230c2225bbad04cf25d7c7b9f7dd1a113ff8a75
RUN apk add --no-cache 'ca-certificates>=20261020-r0'
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
COPY package*.json ./
COPY SKILL.md ./
ENV NODE_ENV=production
EXPOSE 3000
CMD ["node", "dist/index.js"]
