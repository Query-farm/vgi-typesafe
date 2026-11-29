# Copyright 2026 Query Farm LLC - https://query.farm
#
# Single image serving BOTH transports of the vgi-typesafe worker:
#   docker run ... IMG            -> HTTP server on $PORT (default 8000; /health, VGI RPC)
#   docker run -i ... IMG stdio   -> stdio worker DuckDB spawns on-host
# See docker-entrypoint.sh. Orchard runs it with VGI_ORCHARD_HOSTED=1 and $PORT; hosted mode
# is built into vgi-python (>=0.53). Credentials come from DuckDB secrets, never the image.
# syntax=docker/dockerfile:1
FROM python:3.14-slim

ARG VERSION=0.4.1
ARG GIT_COMMIT=unknown
ARG SOURCE_URL=https://github.com/Query-farm/vgi-typesafe

LABEL org.opencontainers.image.title="vgi-typesafe" \
      org.opencontainers.image.description="TypeSafe System One choice questions for DuckDB via VGI (stdio + HTTP)" \
      org.opencontainers.image.source="${SOURCE_URL}" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${GIT_COMMIT}" \
      org.opencontainers.image.licenses="MIT" \
      farm.query.vgi.transports='["http","stdio"]'

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PORT=8000

# curl backs the HEALTHCHECK (HEAD /health: the one probe hosted mode leaves unauthenticated).
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install the worker + HTTP-serving extra (vgi-python[http,oauth]) from the source tree.
COPY pyproject.toml README.md LICENSE ./
COPY vgi_typesafe ./vgi_typesafe
RUN pip install '.[serve]'

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Non-root, with a home it owns: the SDK and its deps write caches under $HOME
# (a root-owned home fails at runtime with PermissionError on ~/.local / ~/.cache).
RUN groupadd --system vgi \
    && useradd --system --gid vgi --home-dir /home/vgi --create-home vgi
ENV HOME=/home/vgi
USER vgi

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=8s \
    CMD curl -fsS -I -o /dev/null "http://localhost:${PORT}/health" || exit 1

ENTRYPOINT ["docker-entrypoint.sh"]
