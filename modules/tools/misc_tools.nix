{ den, ...}:
{
  den.aspects.tools.misc.nixos = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [ unzip zip ];
  };
}
