{ den, inputs, ... }:
{
  # we can import this flakeModule even if we dont have flake-parts as input!
  imports = [ inputs.den.flakeModule ];


  den.hosts.aarch64-linux.dingopaw.users = {
    jaduff.classes = [ "user" "hjem" ];
  };

  # first: `npins add -n darwin github nix-darwin nix-darwin`
  # den.hosts.aarch64-darwin.apple.users.tux.classes = [ "hjem" ];

  # host aspect
  den.aspects.dingopaw= {
    nixos =
      { pkgs, ... }:
      {
        imports = [ ../../_nixos/dingopaw/default.nix ];
  time.timeZone = "Australia/Perth";
  time.hardwareClockInLocalTime = false;

	# NETWORKING
	networking.networkmanager.enable = true;
	networking.hostName = "dingopaw";
	# BOOT
        environment.systemPackages = with pkgs; [
	    dive
	    podman-tui
	    podman-compose
        ];

      };
    includes = with den.aspects; [ 
    ];
  };

}
