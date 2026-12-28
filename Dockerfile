# Dashboard build
FROM node:24-slim AS web
WORKDIR /web
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend .
RUN npm run build

# API, bot and MCP server
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
# Pass a mirror when files.pythonhosted.org is unreachable:
#   docker compose build --build-arg PIP_INDEX_URL=https://<mirror>/simple
ARG PIP_INDEX_URL=https://pypi.org/simple
RUN pip install --no-cache-dir -r requirements.txt
COPY backend backend
COPY --from=web /web/dist frontend/dist
COPY scripts scripts
COPY run.py mcp_server.py ./
ENV HOST=0.0.0.0 PORT=8765
EXPOSE 8765
CMD ["python", "run.py", "--no-browser"]
