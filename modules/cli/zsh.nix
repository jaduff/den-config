# modules/cli/zsh.nix — one aspect, both halves: system (nixos) + user (hjem)
{ den, ... }:
{
  den.aspects.cli.zsh = {
    description = "zsh: enable + login shell on the host, zshrc/completion in $HOME";

    # ---------- SYSTEM half ----------
    nixos = { pkgs, ... }: {
      programs.zsh.enable = true;          # installs zsh + adds it to /etc/shells
      programs.zsh.enableGlobalCompInit = false;

      # the piece that actually changes your login shell (/etc/passwd)
      users.users.jaduff.shell = pkgs.zsh;
    };

    # ---------- USER half ----------
    # hjem has no programs.zsh module, so we ship the rc file and the packages.
    hjem = { pkgs, ... }: {
      packages = [
        pkgs.zsh
        pkgs.zsh-completions            # extra completion definitions
        pkgs.zsh-autosuggestions      # optional: adds coloured suggestions
        pkgs.zsh-syntax-highlighting  # optional: colours commands as you type
      ];

      files.".zshrc" = {
        # if an unmanaged ~/.zshrc exists from the old snowflake config
        clobber = true;

        text = ''
          # ---------------- history ----------------
          HISTFILE=$HOME/.zsh_history
          HISTSIZE=100000
          SAVEHIST=100000
          setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS \
                 EXTENDED_HISTORY SHARE_HISTORY

          # ---------------- completion ----------------
          fpath=(${pkgs.zsh-completions}/share/zsh/site-functions $fpath)

          # fpath=(... zsh-completions ...) stays above this
          zshcache=''${XDG_CACHE_HOME:-$HOME/.cache}/zsh
          mkdir -p $zshcache
          autoload -Uz compinit
          compinit -iC -d $zshcache/zcompdump
          [[ -s $zshcache/zcompdump && ( ! -e $zshcache/zcompdump.zwc || $zshcache/zcompdump -nt $zshcache/zcompdump.zwc ) ]] \
            && zcompile $zshcache/zcompdump


          zstyle ':completion:*' menu select
          zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
          zstyle ':completion:*' squeeze-slashes true
          zstyle ':completion:*' list-dirs-first true
          zstyle ':completion:*' group-name ""
          zstyle ':completion:*' format '%d'

 # ----- keys -----
          bindkey -v
          KEYTIMEOUT=1

          # bindkey -v drops zle's terminfo-derived bindings (they live in the
          # emacs keymap), so Home/End/Delete must be bound in the vi keymaps.
          for _km in viins vicmd; do
            bindkey -M $_km '\e[H'  beginning-of-line
            bindkey -M $_km '\eOH' beginning-of-line
            bindkey -M $_km '\e[F'  end-of-line
            bindkey -M $_km '\eOF' end-of-line
            bindkey -M $_km '\e[3~' delete-char
            bindkey -M $_km '\e[5~' up-line-or-history
            bindkey -M $_km '\e[6~' down-line-or-history
            bindkey -M $_km '\e[1;5D' backward-word
            bindkey -M $_km '\e[1;5C' forward-word
          done
          unset _km

          # optional extras (uncomment with the packages above):
          source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
          source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
        '';
      };
    };
  };
}

