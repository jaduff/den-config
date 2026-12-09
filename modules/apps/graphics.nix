{den, ...}:
{
  den.aspects.apps.graphics.nixos = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [ gimp inkscape blender qalculate-qt
 ];
  };
}
