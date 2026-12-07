{den, ...}:
{
  den.aspects.shared.desktop.nixos {
    includes = with den.aspects; [
    virtualisation.podman
    desktop.desktop-services
    desktop.niri
    desktop.dms
    desktop.kitty
    apps.telegram-desktop
    apps.veracrypt
    apps.nextcloud
    apps.libreoffice
    apps.graphics
    ];
  };
}
