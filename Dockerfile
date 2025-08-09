FROM golang:1.24-alpine AS build

ARG SM_VERSION
ENV BUILD_DIR=/go/src/github.com/squain/assetto-server-manager \
    GO111MODULE=on

# Use Node.js image for building Node dependencies
FROM node:22-alpine AS node-build
WORKDIR /app
COPY cmd/server-manager/typescript ./typescript
RUN cd typescript && npm ci

# Back to the build stage
FROM golang:1.24-alpine AS go-build

ARG SM_VERSION
ENV BUILD_DIR=/go/src/github.com/J/assetto-server-manager \
    GO111MODULE=on

# Install build dependencies including Node.js from the node image
COPY --from=node:22-alpine /usr/local/bin/node /usr/local/bin/
COPY --from=node:22-alpine /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx && \
    apk add --no-cache \
      build-base \
      openssl-dev \
      curl \
      dos2unix \
      zip \
      bash

# Add source and build
WORKDIR ${BUILD_DIR}
COPY . .
COPY --from=node-build /app/typescript/node_modules ./cmd/server-manager/typescript/node_modules
RUN go mod download && \
    go mod tidy && \
    go install github.com/akavel/rsrc@v0.10.2 && \
    VERSION=${SM_VERSION} make deploy && \
    mv cmd/server-manager/build/linux/server-manager /usr/bin/

FROM golang:1.24-alpine AS run

LABEL maintainer="Callum Jones <cj@icj.me>"

ENV SERVER_USER=assetto \
    SERVER_MANAGER_DIR=/home/assetto/server-manager/ \
    SERVER_INSTALL_DIR=/home/assetto/server-manager/assetto \
    LANG=C.UTF-8

# Copy Node.js from the official image
COPY --from=node:22-alpine /usr/local/bin/node /usr/local/bin/
COPY --from=node:22-alpine /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Install runtime dependencies
RUN apk add --no-cache \
      openssl \
      curl \
      ca-certificates \
      bash \
      libstdc++ \
      zlib \
      shadow && \
    # Create user and directories
    adduser -D -h /home/${SERVER_USER} ${SERVER_USER} && \
    mkdir -p ${SERVER_MANAGER_DIR} ${SERVER_INSTALL_DIR} && \
    chown -R ${SERVER_USER}:${SERVER_USER} ${SERVER_MANAGER_DIR} ${SERVER_INSTALL_DIR}

# Copy server manager from build stage
COPY --from=go-build /usr/bin/server-manager /usr/bin/


# Switch to non-root user
USER ${SERVER_USER}
WORKDIR ${SERVER_MANAGER_DIR}

# Set up volumes and ports
VOLUME ["${SERVER_INSTALL_DIR}"]
EXPOSE 8772 9600 8081

ENTRYPOINT ["server-manager"]
