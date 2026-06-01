# claude-sandbox

Arch Linux Docker container for Claude Code with nvim [Claude Code](https://github.com/coder/claudecode.nvim) integration.

For running Clade in *Bypass Permissions* mode, I used the [Trail Of Bits claude-code-devcontainer](https://github.com/trailofbits/claude-code-devcontainer) for some months (thanks!), but it had too much stuff and LoC for my needs.

I only needed filesystem isolation and didn't use VS Code or JetBrains integrations provided by the devcontainer.

I would have liked nvim integration instead :D

So, after some debugging, getting nvim Claude Code integration to work with Code inside a container requires:
- sharing `~/.claude/ide/` so Claude has all the info needed to connect to the websocket MCP server
- making nvim's PID visible to Claude Code for process discovery
- exposing nvim's websocket server to the container on a matching localhost port (with the PID associated to the port matching the one reported in the lock file in the `~/.claude/ide` folder)
- mounting the workspace at the same path inside and outside so file references agree and claude does not complain

The brutal solution used: pass the entire host network and PID namespace 😅🤷‍♂️

If more isolation is needed, I just drop the nvim integration and pass the `--no-pid` and `--no-net` flags.

Arch was chosen because `yay` makes it trivial to install custom tools for Claude inside the container, and bleeding-edge packages are a feature not a bug (**supply chain attacks welcome**).

*Also, claude can now say 'i use arch btw'.*

## Features

- **Auto login** - host credentials mounted into the container by default
- **Shared config** - `agents/`, `skills/`, `projects/`, and `settings.json` shared from host `~/.claude/`
- **Persistent state** - stopped containers resume on next run, preserving installed tools and bash history
- **yay available** - AUR packages installable inside the container

## Setup

```bash
docker build -t claude-sandbox .
chmod +x claude-sandbox
ln -s "$(pwd)/claude-sandbox" ~/.local/bin/claude-sandbox
```

## Usage

```bash
claude-sandbox           # run from any project directory, drops into bash
claude-sandbox --clean   # wipe container and volume, start fresh
claude-sandbox --no-auth # skip host credentials, log in with a different account
claude-sandbox --no-pid --no-net  # disable host PID and network sharing
```
