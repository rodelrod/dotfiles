{ config, pkgs, lib, ... }:

let
  doomCorePath = "${config.home.homeDirectory}/.config/emacs";
  orgTexlive = pkgs.texliveSmall.withPackages (ps: [
    ps.wrapfig
    ps."capt-of"
    ps.dvisvgm
  ]);
in
{
  home.stateVersion = "24.05";
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.home-manager.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;

    settings = {
      include.path = "${config.home.homeDirectory}/.gitconfig.local";
      init.defaultBranch = "main";
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.tmux = {
    enable = true;
    terminal = "screen-256color";
    shortcut = "a"; # Changes prefix to Ctrl-a
    baseIndex = 1;
    keyMode = "vi";
    mouse = true;
    focusEvents = true;
    aggressiveResize = true;
    escapeTime = 0;
    historyLimit = 50000;

    extraConfig = builtins.readFile ../config/tmux/tmux.conf;

    plugins = with pkgs.tmuxPlugins; [
      sensible
      {
        plugin = dracula;
        extraConfig = ''
          set -g @dracula-plugins " "  # Don't show anything on bottom right (empty string shows everything)
          set -g @dracula-show-powerline true
          set -g @dracula-show-flags true
          set -g @dracula-show-left-icon session  # it can accept session, smiley, window, or any character.
          set -g @dracula-border-constrast true
        '';
      }
      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-processes '"~/bin/nvim->nvim *" "~copilot->copilot"'
          set -g @resurrect-strategy-nvim 'session'
          set -g @resurrect-strategy-vim 'session'
        '';
      }
    ];
  };

  programs.zsh = {
    enable = true;
    defaultKeymap = "emacs";
    enableCompletion = true;
    autosuggestion.enable = true;
    shellAliases = {
      ls = "eza --group-directories-first";
      ll = "eza -lah --git --icons=auto --group-directories-first";
      la = "eza -a --group-directories-first";
      lt = "eza --tree --level=2 --icons=auto";
      cd = "z";
      gs = "git status";
      vimlight = "vim -u NONE -i NONE -n";
      doom = "${doomCorePath}/bin/doom";
      new-nix-project = "${config.home.homeDirectory}/dotfiles/scripts/new-nix-project.sh";
      utfnow = "date -u +%Y%m%dT%H%M%S";
    };
    envExtra = ''
      # Local machine-only secrets and overrides.
      [[ -f ~/.zshenv.local ]] && source ~/.zshenv.local
    '';
    initContent = lib.mkMerge [ ''
      setopt extendedglob

      source <(just --completions zsh)

      # Ghostty sends ESC [ 3 ~ for forward delete; make ZLE consume it.
      zmodload zsh/terminfo 2>/dev/null || true
      [[ -n "''${terminfo[kdch1]}" ]] && bindkey "''${terminfo[kdch1]}" delete-char
      bindkey "^[[3~" delete-char

      # Local machine-only secrets and overrides.
      [[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
    '' (lib.mkOrder 2100 ''
      # Rex puts its matching CLI here; restore it after host PATH setup.
      if [[ -n "''${REX_BIN_DIR:-}" ]]; then
        export PATH="$REX_BIN_DIR:$PATH"
      fi
    '') ];
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";

      character = {
        success_symbol = "[>](bold green)";
        error_symbol = "[>](bold red)";
      };

      cmd_duration = {
        min_time = 500;
        format = "[$duration]($style) ";
      };
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = false;
    vimAlias = true;
    withNodeJs = true;
    withPython3 = false;
    withRuby = false;
  };


  home.packages = with pkgs; [
    # CLI tools (cross-platform via Nix)
    aha
    bat
    awscli2
    eza
    fd
    go
    gopls
    graphviz
    htop
    just
    nil # Nix language server used by LazyVim (nil_ls)
    nodejs
    typescript
    typescript-language-server
    plantuml
    qpdf
    pandoc
    pdftk
    orgTexlive
    pcre2
    postgresql
    pwgen
    python3Packages.ipython
    pyright
    ripgrep
    scc
    tree
    uv
    wget
  ];

  xdg.configFile."nvim/init.lua".source = ../config/nvim/init.lua;
  xdg.configFile."nvim/lua/config" = {
    source = ../config/nvim/lua/config;
    recursive = true;
  };
  xdg.configFile."nvim/lua/plugins" = {
    source = ../config/nvim/lua/plugins;
    recursive = true;
  };
  xdg.configFile."nvim/after" = {
    source = ../config/nvim/after;
    recursive = true;
  };
  xdg.configFile."ghostty/config".source = ../config/ghostty/config;

  # Doom Emacs: install/update via scripts/post-install.sh after darwin-rebuild.
}
