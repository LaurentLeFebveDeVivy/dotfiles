#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ln -sfn "$DIR" ~/.dotfiles
sudo darwin-rebuild switch --flake ~/.dotfiles#mac
# darwin-rebuild evaluates the flake as root and can write git objects for
# the dirty working tree into .git owned by root, and (re)write flake.lock
# as root; hand ownership back.
sudo chown -R "$(id -un):$(id -gn)" "$DIR/.git" "$DIR/flake.lock"
