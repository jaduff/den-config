# Docker aspect: Docker Engine (moby) + compose, group membership handled
# by the user aspect.
# Auto-imported by import-tree — do NOT add it to `imports` anywhere.
{ den, ... }:
{
  den.aspects.virtualisation.docker = {
    nixos =
      { pkgs, lib, ... }:
      {
        virtualisation.docker = {
          enable = true;

          # Start dockerd at boot (which is the module default).
          enableOnBoot = lib.mkDefault true;

          # Weekly `docker system prune -af` via docker-prune.service.
          autoPrune = {
            enable = lib.mkDefault true;
            dates = lib.mkDefault "weekly";
            flags = lib.mkDefault [ "--all" ];
          };

          # GPU access from containers. Only meaningful on hosts with the
          # NVIDIA driver enabled; harmless (a no-op) otherwise but off by
          # default so AMD/Intel hosts stay untouched.
          # hardware.nvidia-container-toolkit.enable = true;
        };

        # Recent nixpkgs already ships compose + buildx as cli-plugins inside
        # the docker package, so `docker compose` works out of the box. These
        # are kept for the hyphenated CLI name and for scripts.
        environment.systemPackages = with pkgs; [
          docker-compose
        ];

        # Only needed if system.stateVersion < 22.05, where the legacy NixOS
        # container backend competes for /var/lib/containers. Modern hosts
        # need neither this nor the comment block it came with.
        # boot.enableContainers = false;
      };
  };
}

