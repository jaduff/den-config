{den, ...}:
{
  den.aspects.tools.borg = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [ borgbackup ];
  };
}
