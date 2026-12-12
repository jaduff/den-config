# aspects/system/sops-nix.nix
{ inputs, ... }:
{
  den.aspects.tools.sops-nix.nixos = { config, lib, pkgs, ... }: {
    imports = [ "${inputs.sops-nix.outPath}/modules/sops" ];

    environment.systemPackages = with pkgs; [ sops ssh-to-age age ];

    sops = {
      defaultSopsFile = ./secrets.yaml;
      defaultSopsFormat = "yaml";
      age.keyFile = "/var/lib/sops-nix/key.txt";
      useSystemdActivation = false;
    };
  };
}
