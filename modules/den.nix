{ den, lib, ... }:
{

  den.default = {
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
    ];
  };

  den.aspects.nixpkgs.nixos.nixpkgs.config.allowUnfree = true;


  den.aspects.ignorant.includes = with den.aspects; [
    virtualisation.podman
    desktop.desktop-services
    desktop.niri
    desktop.dms
    desktop.kitty
    apps.telegram-desktop
    apps.veracrypt
    ai.ollama
    tools.nvtop
    apps.nextcloud
    gaming.steam
    apps.libreoffice
    services.wireguard-ignorant
    apps.graphics
  ];

  den.aspects.dingopaw.includes = with den.aspects; [
    virtualisation.docker
    services.wireguard-dingopaw
  ];
}
