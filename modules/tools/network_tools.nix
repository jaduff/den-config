{den, ...}:
{
  den.aspects.tools.network_tools = {pkgs, ...}:{
    environment.systemPackages = with pkgs; [ wget dig ];
  };
}
