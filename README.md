# dotfiles

A reproducible, machine-independent engineering setup for macOS.

## What this repo is for

This repository describes my complete engineering environment as code: macOS system settings, GUI apps, command-line tools, the shell, the editor, the terminal and the configuration for the AI coding agents I work with. Running one command on a Mac turns it into that environment, and running it again keeps the machine in sync with the repo.

The goals are:

- **Reproducible.** Every tool version is pinned in `flake.lock`, so two machines built from the same commit get the same software. Homebrew is also managed declaratively: anything not listed in the config is removed.
- **Machine-independent.** Nothing here is tied to one physical machine. A new or wiped Mac becomes a working setup by cloning the repo and running `./rebuild.sh`. The only machine-specific value is the macOS username, which is a single line in `flake.nix`.
- **Single source of truth.** Configuration lives in this repo and nowhere else. Dotfiles in `$HOME` are symlinks back into the repo, so editing them here is editing them live.

## Architecture

The setup is built on [Nix flakes](https://nixos.wiki/wiki/Flakes) with three layers:

| Layer | File | Responsibility |
|---|---|---|
| Flake entry point | `flake.nix` | Pins all inputs and assembles them into one system output, `darwinConfigurations."mac"` |
| System ([nix-darwin](https://github.com/nix-darwin/nix-darwin)) | `configuration.nix` | macOS defaults and Homebrew brews/casks (via [nix-homebrew](https://github.com/zhaofengli/nix-homebrew)) |
| User ([home-manager](https://github.com/nix-community/home-manager)) | `home.nix` | CLI packages, zsh and starship, login agents, dotfile symlinks, bootstrapping the skillslib repo |

The actual dotfile contents live in `home/`, laid out to mirror their destination under `$HOME`.

```mermaid
flowchart TD
    rebuild["./rebuild.sh"] --> link["~/.dotfiles symlink -> this repo"]
    rebuild --> switch["sudo darwin-rebuild switch --flake ~/.dotfiles#mac"]

    switch --> flake["flake.nix<br/>inputs pinned in flake.lock"]
    flake --> inputs["nixpkgs 26.05 · nix-darwin 26.05<br/>home-manager 26.05 · nix-homebrew"]
    flake --> sys["configuration.nix<br/>(nix-darwin)"]
    flake --> hm["home.nix<br/>(home-manager)"]

    sys --> defaults["macOS defaults<br/>dark mode, key repeat, Dock, Finder, trackpad"]
    sys --> brew["Homebrew<br/>brews + casks, cleanup = zap"]

    hm --> pkgs["Nix packages<br/>ripgrep, neovim, go, nodejs, uv, ..."]
    hm --> shell["zsh + starship"]
    hm --> agent["launchd agent<br/>OpenWhispr at login"]
    hm --> skills["activation hook<br/>clone/pull ~/projects/skillslib"]
    hm --> files["home.file symlinks"]

    files --> nvim["~/.config/nvim"]
    files --> wez["~/.config/wezterm"]
    files --> herdr["~/.config/herdr"]
    files --> claude["~/.claude/settings.json"]
    files --> agents["~/.claude/CLAUDE.md<br/>~/.codex/AGENTS.md<br/>~/.config/opencode/AGENTS.md"]

    nvim & wez & herdr & claude -.->|point back into| repohome["home/ in this repo"]
    agents -.->|all point to| agentsmd["home/AGENTS.md"]
```

### Edit-in-place symlinks

Every entry under `home.file` in `home.nix` uses `config.lib.file.mkOutOfStoreSymlink`. Instead of copying a file into the read-only Nix store, it creates a symlink from `$HOME` to the file in this repo (through `~/.dotfiles`). As a result:

- Editing a file under `home/` takes effect immediately. No rebuild is needed.
- A rebuild is only needed when a linked path is added or removed in `home.nix`, or when anything in `flake.nix`, `configuration.nix` or `home.nix` itself changes.

`home/AGENTS.md` is linked to three places at once, so Claude Code, Codex and OpenCode all share the same global agent instructions.

### Repository layout

```
.
├── flake.nix            # entry point, inputs, username
├── flake.lock           # exact pinned versions of every input
├── configuration.nix    # system level: macOS defaults, Homebrew
├── home.nix             # user level: packages, shell, symlinks
├── rebuild.sh           # apply the configuration
└── home/                # dotfile contents, mirrored into $HOME
    ├── AGENTS.md        # shared instructions for all AI agents
    ├── bin/sc           # shortcut cheat sheet (on PATH)
    ├── .claude/         # Claude Code settings
    └── .config/
        ├── nvim/        # Neovim config (lazy.nvim)
        ├── wezterm/     # WezTerm config
        └── herdr/       # herdr config
```

## Installed software

### Nix packages (`home.nix`)

Installed from nixpkgs into the user profile, at the exact versions pinned in `flake.lock`.

| Package | What it does |
|---|---|
| `ripgrep` | Very fast recursive text search (`rg`). Also used by Neovim's grep picker. |
| `fd` | Fast, user-friendly alternative to `find`. Also used by Neovim's file picker. |
| `fzf` | General-purpose fuzzy finder for the command line. |
| `jq` | Query and transform JSON on the command line. |
| `lazygit` | Terminal UI for git: staging, committing, branching, rebasing. |
| `neovim` | The editor. Configuration lives in `home/.config/nvim`. |
| `go` | The Go toolchain. |
| `nodejs` | Node.js and npm, tracking the LTS release of the pinned nixpkgs (currently 24.x). |
| `postgresql_16` | PostgreSQL 16 client tools (`psql`, `pg_dump`, ...), matching the server version I use. |
| `uv` | Fast Python package and project manager; also manages Python versions. |
| `tree-sitter` | Tree-sitter CLI, needed by nvim-treesitter to compile language parsers. |
| `nerd-fonts.hack` | Hack font patched with Nerd Font icons; used by the terminal and editor. |

home-manager additionally installs and configures:

| Program | What it does |
|---|---|
| `zsh` | The shell, with autosuggestions (`Ctrl+F` accepts), syntax highlighting and git/agent aliases. |
| `starship` | Minimal, fast shell prompt showing directory, git branch/status and command duration. |

### Homebrew (`configuration.nix`)

Homebrew itself is installed by `nix-homebrew`, and the package list is managed by nix-darwin. `onActivation.cleanup = "zap"` means anything installed through Homebrew that is **not** listed here gets uninstalled on rebuild, so this list is the complete Homebrew state of the machine.

**Brews (CLI tools)**

| Brew | What it does |
|---|---|
| `herdr` | Terminal multiplexer built for running and supervising AI coding agents in panes, tabs and workspaces. Keys are tmux-style with a `Ctrl+B` prefix. |

**Casks (apps)**

| Cask | What it does |
|---|---|
| `wezterm` | GPU-accelerated terminal emulator, configured in Lua. |
| `claude-code` | Anthropic's Claude Code CLI coding agent (`claude`, aliased to `cc`). |
| `antigravity-cli` | Google Antigravity terminal coding agent (`agy`). |
| `openwhispr` | Voice dictation app, used to talk to the coding agents. Started at login by a launchd agent. |
| `docker-desktop` | Docker engine, CLI and desktop app for building and running containers. |

### Neovim plugins

Not installed by Nix: [lazy.nvim](https://github.com/folke/lazy.nvim) bootstraps itself on first launch and installs these, pinned in `home/.config/nvim/lazy-lock.json`.

| Plugin | What it does |
|---|---|
| `catppuccin/nvim` | Color scheme (mocha flavour). |
| `nvim-treesitter` | Syntax-tree based highlighting for lua, vim, bash, markdown and more. |
| `oil.nvim` | Edit the file system like a buffer (`<leader>e`). |
| `snacks.nvim` | Pickers for files (`<leader>f`), grep (`<leader>s`) and buffers (`<leader>b`), plus notifications and input UI. |
| `neogit` + `diffview.nvim` | Magit-style git UI (`<leader>g`) with side-by-side diffs. |
| `gitsigns.nvim` | Git change markers in the gutter and inline blame for the current line. |
| `which-key.nvim` | Popup listing available keybindings after pressing the leader key. |
| `render-markdown.nvim` | Renders markdown nicely inside the buffer. |

### Other things set up on activation

- **skillslib.** An activation hook clones [skillslib](https://github.com/LaurentLeFebveDeVivy/skillslib) into `~/projects/skillslib`, or fast-forwards it if it already exists, and adds its `bin/` to `PATH`. A failed clone or pull only prints a warning and never aborts the rebuild.
- **macOS defaults.** Dark mode, fast key repeat, auto-hidden menu bar and Dock, all file extensions shown, Finder list view, no desktop icons, tap-to-click.

## `rebuild.sh`

`./rebuild.sh` is the single command that applies the configuration. It does three things:

1. **Creates the `~/.dotfiles` symlink.** It resolves the repo's real location and runs `ln -sfn <repo> ~/.dotfiles`. All dotfile symlinks point through `~/.dotfiles`, so the repo can be cloned anywhere.
2. **Builds and switches the system.** It runs `sudo darwin-rebuild switch --flake ~/.dotfiles#mac`, which evaluates the flake, builds the whole system (nix-darwin and home-manager), and activates it: applies macOS defaults, installs and removes Homebrew packages, installs Nix packages, creates the symlinks, registers launchd agents and runs activation hooks such as the skillslib bootstrap. This needs `sudo` because it changes system-level state.
3. **Hands file ownership back.** Because `darwin-rebuild` evaluates the flake as root, it can leave root-owned objects in `.git` and a root-owned `flake.lock`. The script runs `chown -R` on both so normal git commands keep working.

To check the configuration without applying anything:

```sh
nix flake check                                     # evaluate the flake
nix build ~/.dotfiles#darwinConfigurations.mac.system   # build without activating
```

## Setting up a new machine

1. Install [Determinate Nix](https://determinate.systems/nix-installer/). It owns the Nix daemon, which is why `configuration.nix` sets `nix.enable = false`.
2. Clone this repo.
3. If your macOS username is not `laurentlefebvedevivy`, change the `user` line in `flake.nix`.
4. Run `./rebuild.sh`.
5. Grant OpenWhispr microphone and Accessibility permissions once, by hand.

The configuration targets Apple Silicon (`aarch64-darwin`). For an Intel Mac, change `nixpkgs.hostPlatform` in `configuration.nix` to `x86_64-darwin`.
