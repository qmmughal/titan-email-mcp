FROM node:22-alpine AS builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:22-alpine AS runtime
LABEL org.opencontainers.image.source="https://github.com/qmmughal/titan-email-mcp"
LABEL org.opencontainers.image.description="MCP server connecting Claude or any MCP client to a Titan Email mailbox over IMAP/SMTP (including GoDaddy Titan mailboxes)."
LABEL org.opencontainers.image.licenses="MIT"

WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund && npm cache clean --force
COPY --from=builder /app/dist ./dist
COPY README.md LICENSE llms.txt server.json ./

USER node
ENTRYPOINT ["node", "/app/dist/index.js"]
