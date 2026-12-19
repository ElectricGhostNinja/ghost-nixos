# Your zsh setup (based on github.com/radleylewis/zsh, MIT — see ./LICENSE),
# translated to home-manager. Plugins come from nixpkgs instead of runtime
# `git clone`, fzf/oh-my-posh paths point into the Nix store.
#
# aliases.zsh / bindings.zsh / fzf.zsh are kept verbatim from that repo and
# sourced from the store — edit them here, then rebuild.
{
  flake.modules.nixos.zsh = {
    programs.zsh = {
      enable = true;
      # home-manager runs compinit with a cached dump; skip the global one.
      enableGlobalCompInit = false;
    };
  };

  flake.modules.homeManager.zsh =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      plugin = pkg: path: "source ${pkg}/share/zsh/plugins/${path}";
    in
    {
      home.packages = with pkgs; [
        eza
        bat
        fd
        ripgrep
        fzf
        zoxide
        oh-my-posh
        lf
        gammastep
        fastfetch
      ];

      home.sessionPath = [ "$HOME/.local/bin" ];
      home.sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
        MANPAGER = "sh -c 'col -bx | bat -l man -p'";
        MANROFFOPT = "-c";
        # Prompt theme; override (e.g. in local.zsh's parent env) to switch themes
        OH_MY_POSH_CONFIG = "${pkgs.oh-my-posh}/share/oh-my-posh/themes/amro.omp.json";
      };

      programs.zsh = {
        enable = true;
        dotDir = "${config.xdg.configHome}/zsh"; # ZDOTDIR, as before

        history = {
          path = "${config.xdg.stateHome}/zsh/history";
          size = 100000;
          save = 100000;
          share = true;
          append = true; # zsh default; HM would otherwise unset it
          ignoreDups = true;
          ignoreSpace = true;
          expireDuplicatesFirst = true;
          findNoDups = true;
          extended = true;
        };

        setOptions = [
          "HIST_VERIFY"
          "HIST_REDUCE_BLANKS"
          "AUTOCD"
          "NOBEEP"
          "NUMERIC_GLOB_SORT"
        ];

        completionInit = ''
          autoload -Uz compinit
          [[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p "$XDG_CACHE_HOME/zsh"
          compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
        '';

        # Same order as the original .zshrc (runs after compinit).
        initContent = lib.mkOrder 1000 ''
          export GPG_TTY=$TTY

          _comp_options+=(globdots)
          zstyle ':completion:*' menu select
          zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
          zstyle ':completion:*' list-colors "''${(@s.:.)LS_COLORS}"

          eval "$(${lib.getExe pkgs.zoxide} init zsh)"
          source <(${lib.getExe pkgs.fzf} --zsh)

          source ${./fzf.zsh}
          source ${./aliases.zsh}
          source ${./bindings.zsh}

          # Plugins (order matters; history-substring-search after the highlighter)
          ZSH_AUTOSUGGEST_STRATEGY=(history completion)
          ${plugin pkgs.zsh-autosuggestions "zsh-autosuggestions/zsh-autosuggestions.zsh"}
          source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
          ${plugin pkgs.zsh-fast-syntax-highlighting "fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"}
          ${plugin pkgs.zsh-history-substring-search "zsh-history-substring-search/zsh-history-substring-search.zsh"}

          # Prompt
          export VIRTUAL_ENV_DISABLE_PROMPT=1
          FUNCNEST=100
          eval "$(${lib.getExe pkgs.oh-my-posh} init zsh --config "''${OH_MY_POSH_CONFIG:-${pkgs.oh-my-posh}/share/oh-my-posh/themes/amro.omp.json}")"

          # Machine-local, untracked overrides
          [[ -f "$ZDOTDIR/local.zsh" ]] && source "$ZDOTDIR/local.zsh"

          # System info on new terminals only: not in nested shells, editors'
          # terminals or when output isn't a TTY. NO_FASTFETCH=1 to skip.
          if [[ -o interactive && -t 1 && $SHLVL -le 1 && -z $INSIDE_EMACS && -z $NO_FASTFETCH ]]; then
            ${lib.getExe pkgs.fastfetch}
          fi
        '';
      };
    };
}
