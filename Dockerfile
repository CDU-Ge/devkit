# syntax=docker/dockerfile:1.7

FROM node:24 AS node
FROM oven/bun@sha256:e10577f0db68676a7024391c6e5cb4b879ebd17188ab750cf10024a6d700e5c4 AS bun
FROM ghcr.io/astral-sh/uv:latest AS uv
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG APT_CACHE_PROXY
ARG BUN_REGISTRY
ARG HTTP_PROXY
ARG HTTPS_PROXY
ARG NO_PROXY
ARG http_proxy
ARG https_proxy
ARG no_proxy

USER root

COPY --from=uv /uv /uvx /usr/local/bin/
COPY --from=node /usr/local/bin/node /usr/local/bin/
COPY --from=node /usr/local/bin/corepack /usr/local/bin/
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --from=bun /usr/local/bin/bun /usr/local/bin/bunx /usr/local/bin/

RUN set -eux; \
    ln -sf /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
    ln -sf /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx; \
    corepack enable; \
    node --version; \
    npm --version; \
    bun --version; \
    uv --version

RUN if [ -n "$APT_CACHE_PROXY" ]; then \
        echo "Acquire::http::Proxy \"$APT_CACHE_PROXY\";" > /etc/apt/apt.conf.d/01proxy; \
        echo "Acquire::https::Proxy \"$APT_CACHE_PROXY\";" >> /etc/apt/apt.conf.d/01proxy; \
    fi

RUN if [ -n "$BUN_REGISTRY" ]; then \
        mkdir -p /usr/local/etc; \
        echo "registry=$BUN_REGISTRY" > /usr/local/etc/npmrc; \
    fi

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        python3 \
        python3-dev \
        python3-venv \
        unzip \
        wget \
        zip \
    && rm -rf /var/lib/apt/lists/*

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
        bat \
        fd-find \
        jq \
        less \
        ripgrep \
        shellcheck \
        tree \
    && ln -sf /usr/bin/batcat /usr/local/bin/bat \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

ARG USERNAME=vscode

ENV BUN_REGISTRY="$BUN_REGISTRY" \
    BUN_INSTALL="/home/${USERNAME}/.bun" \
    BUN_INSTALL_CACHE_DIR="/home/${USERNAME}/.bun/install/cache" \
    HTTP_PROXY="" \
    HTTPS_PROXY="" \
    NPM_CONFIG_REGISTRY="$BUN_REGISTRY" \
    NO_PROXY="" \
    http_proxy="" \
    https_proxy="" \
    no_proxy="" \
    npm_config_registry="$BUN_REGISTRY" \
    REMOTE_USER="$USERNAME"

RUN set -eux; \
    mkdir -p \
        "/home/${USERNAME}/.bun/bin" \
        "/home/${USERNAME}/.bun/install/cache" \
        "/home/${USERNAME}/.bun/install/global"; \
    chown -R "${USERNAME}:$(id -gn "${USERNAME}")" "/home/${USERNAME}/.bun"

ENV PATH="/home/${USERNAME}/.bun/bin:${PATH}"

USER ${USERNAME}
WORKDIR /workspaces
