{ config, lib, pkgs, user, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  skillslibDir = "${config.home.homeDirectory}/projects/skillslib";
  # HTTPS, not SSH: the repo is public, and this clone runs during activation
  # on possibly-brand-new machines that don't have a GitHub SSH key set up yet.
  skillslibRemote = "https://github.com/LaurentLeFebveDeVivy/skillslib.git";
in

{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    # cli i use constantly
    ripgrep   # fast search
    fd        # fast find
    fzf       # fuzzy finder
    jq        # json on the command line
    lazygit
    neovim
    go            # golang 1.26
    nodejs        # node + npm, current LTS of the pinned nixpkgs (24.x)
    postgresql_16 # psql client, matches server v16
    uv            # python package/project manager
    tree-sitter   # CLI required by nvim-treesitter (main branch) to build parsers
    # the font everything renders in
    nerd-fonts.hack
  ];
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";
  home.sessionPath = [ "${dotfiles}/home/bin" "${skillslibDir}/bin" ];

  # Bootstraps ~/projects/skillslib on machines that don't have it yet, and
  # keeps it current on every rebuild. Never aborts the rebuild: a failed
  # clone/pull (offline, remote not set up yet, diverged history) just warns
  # and leaves whatever checkout is already on disk in place.
  home.activation.skillslib = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    GIT="${pkgs.git}/bin/git"
    if [ -d "${skillslibDir}/.git" ]; then
      # Force the remote to the canonical HTTPS URL every run: activation
      # scripts have no ssh binary on PATH, so a clone/remote that drifted
      # to an SSH URL (e.g. from a manual `git clone git@...` done outside
      # this hook) would otherwise fail here with "cannot run ssh".
      $DRY_RUN_CMD "$GIT" -C "${skillslibDir}" remote set-url origin "${skillslibRemote}"
      $DRY_RUN_CMD "$GIT" -C "${skillslibDir}" pull --ff-only \
        || echo "skillslib: pull failed (offline, or local changes?) - leaving existing checkout as-is" >&2
    else
      $DRY_RUN_CMD "$GIT" clone "${skillslibRemote}" "${skillslibDir}" \
        || echo "skillslib: clone failed (offline?) - will retry next rebuild" >&2
    fi
  '';

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
    initContent = ''
      bindkey '^f' autosuggest-accept
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude --dangerously-skip-permissions";
      co = "codex --full-auto";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
    };
  };

  # Voice dictation for every agent (claude, agy, ...): start OpenWhispr at login.
  # `open -a` exits right away and is a no-op if the app is already running,
  # so no KeepAlive. Mic + Accessibility permissions are granted once by hand.
  launchd.agents.openwhispr = {
    enable = true;
    config = {
      ProgramArguments = [ "/usr/bin/open" "-a" "OpenWhispr" ];
      RunAtLoad = true;
    };
  };

  # Edit-in-place: the real file stays in my repo, ~/.config just points at it.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/settings.json";

  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".codex/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".config/opencode/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
}
