{ den, inputs, ... }:
{
  # we can import this flakeModule even if we dont have flake-parts as input!
  imports = [ inputs.den.flakeModule ];


  den.hosts.aarch64-linux.dinogpaw.users = {
    jaduff.classes = [ "user" "hjem" ];
  };

  # first: `npins add -n darwin github nix-darwin nix-darwin`
  # den.hosts.aarch64-darwin.apple.users.tux.classes = [ "hjem" ];

  # host aspect
  den.aspects.dinogpaw= {
    nixos =
      { pkgs, ... }:
      {
        imports = [ ../../_nixos/dinogpaw/default.nix ];
  time.timeZone = "Australia/Perth";
  time.hardwareClockInLocalTime = false;

	# NETWORKING
	networking.networkmanager.enable = true;
	networking.hostName = "dinogpaw";
        system.stateVersion = "21.11";
	# BOOT
	  # Enable cross-building on the pi
	boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
	boot.supportedFilesystems = [ "ntfs" ];
	virtualisation.libvirtd.enable = true;
	#  boot.binfmt.emulatedSystems = ["aarch64-linux"];
        environment.systemPackages = with pkgs; [
	    dive
	    podman-tui
	    podman-compose
        ];

      };
    includes = with den.aspects; [ 
    system.boot
    ];
  };

}
