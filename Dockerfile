FROM node:22-bookworm-slim
RUN npm install -g @mariozechner/pi-coding-agent@0.73.1 && npm cache clean --force
USER node
WORKDIR /workspace
COPY models.json /home/node/.pi/agent/models.json
ENV PI_SKIP_VERSION_CHECK=1
ENTRYPOINT ["pi", "--provider", "local", "--model", "qwen2.5:0.5b", "--no-session", "--no-extensions", "--no-skills", "--tools", "read"]
