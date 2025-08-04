FROM golang:1.24 AS build

ARG SM_VERSION
ENV DEBIAN_FRONTEND=noninteractive \
    BUILD_DIR=${GOPATH}/src/github.com/squain/assetto-server-manager \
    GO111MODULE=on

# Install build dependencies including Node.js
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential \
      libssl-dev \
      curl \
      nodejs \
      tofrodos \
      dos2unix \
      zip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Add source and build
WORKDIR ${BUILD_DIR}
COPY . .
RUN go mod download && \
    go mod tidy && \
    go install github.com/akavel/rsrc@v0.10.2 && \
    # Install TypeScript dependencies
    cd cmd/server-manager/typescript && npm ci && cd ../../.. && \
    VERSION=${SM_VERSION} make deploy && \
    mv cmd/server-manager/build/linux/server-manager /usr/bin/

FROM ubuntu:24.04 AS run

LABEL maintainer="Callum Jones <cj@icj.me>"

ENV DEBIAN_FRONTEND=noninteractive \
    SERVER_USER=assetto \
    SERVER_MANAGER_DIR=/home/assetto/server-manager/ \
    SERVER_INSTALL_DIR=/home/assetto/server-manager/assetto \
    LANG=C.UTF-8 \
    STEAMCMD_URL="http://media.steampowered.com/installer/steamcmd_linux.tar.gz" \
    STEAMROOT=/opt/steamcmd

# Install dependencies in a single layer
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential \
      libssl-dev \
      curl \
      nodejs \
      zlib1g \
      ca-certificates && \
    # Install 32-bit libraries only on x86_64 architecture
    if [ "$(uname -m)" = "x86_64" ]; then \
      apt-get install -y --no-install-recommends \
        lib32gcc-s1 \
        lib32stdc++6 \
        lib32z1; \
    fi && \
    # Install Node.js
    curl -sL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get update && \
    apt-get install -y --no-install-recommends nodejs && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* && \
    # Set up steam
    mkdir -p ${STEAMROOT} && \
    # Create user and directories
    useradd -ms /bin/bash ${SERVER_USER} && \
    mkdir -p ${SERVER_MANAGER_DIR} ${SERVER_INSTALL_DIR} && \
    chown -R ${SERVER_USER}:${SERVER_USER} ${SERVER_MANAGER_DIR} ${SERVER_INSTALL_DIR}

# Install SteamCMD
WORKDIR ${STEAMROOT}
RUN curl -s ${STEAMCMD_URL} | tar -xz && \
    chmod +x steamcmd.sh && \
    ./steamcmd.sh +login anonymous +quit || true

# Add steamcmd to PATH
ENV PATH="${STEAMROOT}:${PATH}"

# Copy server manager from build stage
COPY --from=build /usr/bin/server-manager /usr/bin/

# Switch to non-root user
USER ${SERVER_USER}
WORKDIR ${SERVER_MANAGER_DIR}

# Set up volumes and ports
VOLUME ["${SERVER_INSTALL_DIR}"]
EXPOSE 8772 9600 8081

ENTRYPOINT ["server-manager"]
