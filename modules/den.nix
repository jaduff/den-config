{ den, lib, ... }:
{


  den.default = {
    nixos.nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nixos.system.nixos.tags = [ "den" ];
    includes = with den.aspects; [
      tools.git
      nixpkgs
      tools.direnv
      cli.vim
      tools.sudo
      tools.npins
      tools.btop
      cli.tmux
      tools.sops-nix
      services.time-sync
      services.ssh
      cli.zsh
      tools.borg
      tools.network_tools
      tools.misc
      tools.borg
    ];
  };

  den.aspects.nixpkgs.nixos.nixpkgs.config.allowUnfree = true;


  den.aspects.ignorant.includes = with den.aspects; [
    ai.ollama
    tools.nvtop
    gaming.steam
    services.wireguard-ignorant
    shared.desktop
    apps.llama-cpp
    services.printing
  ];

  den.aspects.carnifex.includes = with den.aspects; [
    ai.ollama
    services.wireguard-carnifex
    shared.desktop
    gaming.steam
    # services.wireguard-carnifex
  ];

  den.aspects.dingopaw.includes = with den.aspects; [
    virtualisation.docker
    services.wireguard-dingopaw
  ];
}
