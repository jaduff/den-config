{den, ...}:
{
  den.aspects.apps.graphics= {pkgs, ...}: {
    environment.systemPackages = with pkgs; [ gimp inkscape];
  };
}
