# modules/features/zsh/default.nix
# Import via import-tree: `imports = [ (inputs.import-tree ./modules) ]` picks up ./modules.
{ den, lib, ... }:
{
  den.aspects.cli.zsh = {
    description = "zsh: completion + history, no prompt or colour theming";

    # Plain aspect (not `{ user }: ...`). Parametric aspects at host scope emit
    # class-locally on the host, where `homeManager` is inert, so home content
    # from a `{ user, ... }` aspect never reaches Home Manager.
    homeManager = { ... }: {
      programs.zsh = {
        enable = true;

        # --- keep: completion ---
        enableCompletion = true;

        # --- optional extras: usability, not theming ---
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        historySubstringSearch.enable = true;

        # --- keep: history quality of life ---
        history = {
          size = 100000;
          save = 100000;
          ignoreDups = true;
          ignoreSpace = true;
          share = true;
          extended = true;
        };

        # Completion behaviour lives here; nothing sets PS1, colours, or a theme.
        initContent = ''
          # menu on first Tab, then cycle; case-insensitive matching
          zstyle ':completion:*' menu select
          zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
          zstyle ':completion:*' squeeze-slashes true
          zstyle ':completion:*' list-dirs-first true

          # vi keybindings — drop these two lines if you prefer emacs
          bindkey -v
        '';

        # no shellAliases with `toilet`, no starship, no oh-my-zsh
        shellAliases = { };
      };
    };
  };
}

