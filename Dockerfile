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
  curl \
  ripgrep \
  fd \
  ca-certificates

# Install and configure Nix for evaluation only (nix eval, nix flake show, nix flake check --no-build).
# Note: derivation builds (nix build, nix shell, plain nix flake check) are not supported
# without a writable /nix store and sandbox = false.
RUN apk add --no-cache nix \
 && rm -f /etc/profile.d/nix-remote.sh \
 && mkdir -p /etc/nix \
 && echo 'experimental-features = nix-command flakes' > /etc/nix/nix.conf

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
