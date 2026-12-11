FROM node:26-trixie

# Install dependencies including inotify-tools for the watcher
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    openssh-client \
    curl \
    inotify-tools \
    libxkbcommon0 \
    bubblewrap \
    && rm -rf /var/lib/apt/lists/*

RUN npm install --global npm@12.2.3

# Set working directory to /app
WORKDIR /app

# Copy package files and install dependencies (cached layer)
COPY package.json package-lock.json ./
RUN npm ci

# Create required directories with proper ownership
RUN mkdir -p /home/node/.gemini /home/node/.ssh \
    /app/tasks/inbox /app/tasks/done /app/tasks/failed /app/tasks/logs && \
    chown -R node:node /home/node /app/tasks

# Copy entrypoint (will be overridden by bind mount at runtime — that's intentional
# so changes to entrypoint.sh don't require a rebuild)
COPY entrypoint.sh /app/entrypoint.sh

# Ensure node user owns the working directory
RUN chown -R node:node /app

# Run container as non-root node user (UID 1000)
USER node

# Expose Next.js default port
EXPOSE 3000

# Refresh the workspace dependencies at startup, then run the CMD
ENTRYPOINT ["bash", "/app/entrypoint.sh"]
CMD ["sleep", "infinity"]
