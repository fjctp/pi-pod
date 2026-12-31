FROM docker.io/oven/bun:1.5.0-alpine

# Use default user: bun:bun (1000:1000).
ARG USER_NAME=bun
ARG PI_VERSION=1.12.0

# Define variables
ENV HOME_DIR="/home/${USER_NAME}"
ENV WORK_DIR="${HOME_DIR}/workdir"
ENV PI_BIN_DIR="${HOME_DIR}/pi-bin"
ENV PI_CFG_DIR="${HOME_DIR}/.pi"

# Create directories with correct permissions
RUN mkdir -p ${WORK_DIR} ${PI_BIN_DIR} ${PI_CFG_DIR} \
 && chown -R ${USER_NAME}:${USER_NAME} ${WORK_DIR} ${PI_BIN_DIR} ${PI_CFG_DIR}

# Install tools
RUN apk add --no-cache \
  npm \
  bash \
  git \
  jujutsu \
  nix \
  curl \
  ripgrep \
  fd \
  ca-certificates

# Configure Nix for single-user mode inside an unprivileged container
RUN rm -f /etc/profile.d/nix-remote.sh \
 && mkdir -p /etc/nix /nix/store /nix/var/nix \
 && printf '%s\n' \
    'build-users-group =' \
    'sandbox = false' \
    'filter-syscalls = false' \
    'experimental-features = nix-command flakes' \
    > /etc/nix/nix.conf \
 && chown -R ${USER_NAME}:${USER_NAME} /nix \
 && chmod 1777 /nix /nix/store /nix/var /nix/var/nix
ENV NIX_SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt

# Set user/group and workdir
USER ${USER_NAME}:${USER_NAME}
WORKDIR ${WORK_DIR}

# Install pi-agent and add it to PATH
RUN cd ${PI_BIN_DIR} && bun add @earendil-works/pi-coding-agent@${PI_VERSION}
ENV PATH=${PI_BIN_DIR}/node_modules/.bin:$PATH

# Define volumes
VOLUME [ "${PI_CFG_DIR}" ]
VOLUME [ "${WORK_DIR}" ]

# Set entrypoint to `pi` binary
ENTRYPOINT ["pi"]
