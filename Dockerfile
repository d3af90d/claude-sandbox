FROM archlinux:base-devel

# base-devel: needed to build AUR packages with yay
# bubblewrap + socat: Claude Code's internal tool sandboxing
# ripgrep: used by Claude Code for codebase search
RUN pacman -Syu --noconfirm \
    && pacman -S --noconfirm --needed \
        curl \
        git \
        ripgrep \
        bubblewrap \
        socat \
        sudo \
        nodejs \
        npm \
    && pacman -Scc --noconfirm

# UID 1000 matches the typical first user on Arch, so bind-mounted host
# files are readable/writable without permission issues.
RUN useradd -m -s /bin/bash -u 1000 claude \
    && echo "claude ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/claude \
    && chmod 0440 /etc/sudoers.d/claude

USER claude
ENV HOME=/home/claude
ENV BASHRC=$HOME/.bashrc
ENV PATH="$HOME/.local/bin:$PATH"

# Pre-create ~/.claude owned by claude so the named volume initialises
# with the right ownership on first use.
RUN mkdir -p $HOME/.claude

# makepkg refuses to run as root, so yay must be built after USER claude.
RUN cd /tmp \
    && git clone https://aur.archlinux.org/yay.git \
    && cd yay \
    && makepkg -si --noconfirm \
    && rm -rf /tmp/yay

RUN yay -S --noconfirm claude-code

# Alias skips the permission prompt; HISTFILE persists history in the named volume.
RUN echo '' >> "$BASHRC" \
    && echo 'alias claude="claude --dangerously-skip-permissions"' >> "$BASHRC" \
    && echo 'HISTFILE=$HOME/.claude/.bash_history' >> "$BASHRC" \
    && echo 'HISTSIZE=10000' >> "$BASHRC" \
    && echo 'HISTFILESIZE=10000' >> "$BASHRC" \
    && echo 'HISTCONTROL=ignoredups:erasedups' >> "$BASHRC"

ENTRYPOINT ["/bin/bash"]
