{den, ...}:
{
  den.aspects.tools.borg.nixos  = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [ borgbackup cryptsetup];
  };
}
