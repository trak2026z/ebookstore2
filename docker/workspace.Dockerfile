# syntax=docker/dockerfile:1.7
FROM node:24.16.0-bookworm-slim

LABEL org.opencontainers.image.title="ebookstore2 development workspace" \
      org.opencontainers.image.description="Non-root Node.js workspace for S0-T01 and S0-T02"

ENV NODE_ENV=development \
    HOME=/home/node \
    NPM_CONFIG_CACHE=/home/node/.npm \
    NPM_CONFIG_UPDATE_NOTIFIER=false \
    NPM_CONFIG_FUND=false

# WHY: repository validation uses `git ls-files` to distinguish tracked
# macOS artifacts from harmless files generated locally by Finder.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && git config --system --add safe.directory /workspace \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

USER node

CMD ["sleep", "infinity"]
