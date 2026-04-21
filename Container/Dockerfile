FROM ubuntu:24.04

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=${USER_UID}

ENV DEBIAN_FRONTEND=noninteractive

# Core dev tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    wget \
    ca-certificates \
    sudo \
    tmux \
    tree \
    python3 \
    python3-pip \
    python3-venv \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Node.js 22 LTS — required for MCP servers (context7, web-search, playwright)
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && npm config set fund false \
    && npm config set update-notifier false

# Non-root user with passwordless sudo
RUN groupadd --gid ${USER_GID} ${USERNAME} 2>/dev/null \
    || groupmod -n "${USERNAME}" "$(getent group ${USER_GID} | cut -d: -f1)" \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} -s /bin/bash 2>/dev/null \
    || (usermod -l "${USERNAME}" "$(getent passwd ${USER_UID} | cut -d: -f1)" \
        && usermod -d "/home/${USERNAME}" -m "${USERNAME}" \
        && chsh -s /bin/bash "${USERNAME}") \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# Pre-install MCP server packages globally (avoids cold-start download latency)
RUN npm install -g \
    @upstash/context7-mcp \
    open-websearch

# Install opencode using the provided script
RUN curl -fsSL https://opencode.ai/install | bash \
    && mv /root/.opencode/bin/opencode /usr/bin/opencode

# Workspace and config directories
RUN mkdir -p /workspaces && chown ${USERNAME}:${USERNAME} /workspaces
RUN mkdir -p /home/${USERNAME}/.config/opencode/skills \
    && mkdir -p /home/${USERNAME}/.config/opencode/agents \
    && mkdir -p /home/${USERNAME}/.local/share/opencode \
    && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}/.config \
    && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}/.local

# Agents and Skills Inclusion
COPY agents/ /home/${USERNAME}/.config/opencode/agents/
COPY skills/ /home/${USERNAME}/.config/opencode/skills/
COPY opencode.json /home/${USERNAME}/.config/opencode/opencode.json
RUN chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}/.config/opencode

USER ${USERNAME}

# Set workspace as the default working directory
WORKDIR /workspace

CMD ["bash"]