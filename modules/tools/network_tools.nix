{den, ...}:
{
  den.aspects.tools.network_tools.nixos = {pkgs, ...}:{
    environment.systemPackages = with pkgs; [ wget dig ];
  };
}
