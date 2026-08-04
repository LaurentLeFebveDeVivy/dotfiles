# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal macOS dotfiles managed with Nix flakes: `nix-darwin` for system-level settings and Homebrew, `home-manager` for the user environment and dotfiles. Single-host setup (`darwinConfigurations."mac"`), aarch64-darwin only.

## Commands

Apply the configuration (requires sudo, actually switches the running system):
```
./rebuild.sh
```
This symlinks the repo to `~/.dotfiles` and runs `sudo darwin-rebuild switch --flake ~/.dotfiles#mac`.

Check the flake without applying anything (closest thing to a build/lint check):
```
nix flake check
```

Build the system closure without activating it (useful for validating changes before running `rebuild.sh`):
```
nix build ~/.dotfiles#darwinConfigurations.mac.system
```

There is no separate test suite; correctness is verified by `nix flake check` / `nix build` succeeding and, ultimately, by `rebuild.sh` applying cleanly.

## Architecture

- `flake.nix` — entry point. Declares inputs (`nixpkgs`, `nix-darwin`, `home-manager`, `nix-homebrew`, all pinned to matching `26.05` release branches) and wires them into a single `darwinConfigurations."mac"` output. The `user` let-binding at the top is the one line to edit if the macOS username differs from `laurentlefebvedevivy`.
- `configuration.nix` — system-level (`nix-darwin`) config: macOS defaults (`system.defaults`), Homebrew casks/brews via `nix-homebrew`, and `nix.enable = false` because Determinate Nix already owns the daemon.
- `home.nix` — user-level (`home-manager`) config: shell (zsh + starship), packages, session variables, and the `home.file.*` block that links dotfiles into place.
- `home/` — the actual dotfile contents (nvim, wezterm, herdr, `.claude/settings.json`), organized to mirror their destination under `$HOME`.

### Edit-in-place symlink pattern

Every entry under `home.file` in `home.nix` uses `config.lib.file.mkOutOfStoreSymlink` to point `$HOME` at the corresponding file inside this repo (via the `~/.dotfiles` symlink created by `rebuild.sh`), rather than copying it into the Nix store. This means files under `home/` can be edited directly and take effect immediately without a rebuild — only *adding or removing* a linked path requires editing `home.nix` and re-running `rebuild.sh`.

One file, `home/AGENTS.md`, is fanned out to three destinations at once (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md`), so it's shared guidance across Claude Code, Codex, and OpenCode — edit it once, all three pick it up.
