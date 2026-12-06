# Port of the old `services.wireguard.ignorant` NixOS module.
#
# The old `enable` option is gone: in Den an aspect is opt-in by inclusion.
# Include `den.aspects.wireguard.ignorant` from the host that should have it.
#
# Name note: this is `den.aspects.wireguard.ignorant` (nested aspect), which is
# NOT the same thing as `den.aspects.ignorant` (the auto-created aspect for the
# host named `ignorant`).

{ den, inputs, ... }:
{
  den.aspects.services.wireguard-ignorant = {
    includes = with den.aspects; [ tools.sops-nix ];
    nixos =
      { config, pkgs, ... }:
      {
        # sops-nix is not among the noflake template's pinned sources yet:
        #   npins add git https://github.com/Mic92/sops-nix
        # Then it appears as `inputs.sops-nix` here. Importing it inside the
        # aspect is correct but slightly wasteful if several aspects need it —
        # hoist it to `den.default.nixos.imports` once that's the case.
        sops.secrets = {
          wg-ignorant-private = {
            sopsFile = ./wireguard-secrets.yaml; # modules/ -> project root
            owner = "jaduff";
            mode = "0400";
          };
          wg-ignorant-public = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
          wg-dingopaw-public = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
          wg-jaduff-private = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
          wg-jaduff-public = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
        };

        # --- NAT / firewall ----------------------------------------------
        networking.nat = {
          enable = true;
          externalInterface = "eth0";
          internalInterfaces = [ "wg0" ];
        };

        networking.firewall.allowedUDPPorts = [ 51820 ];

        # --- WireGuard ----------------------------------------------------
        networking.wireguard.enable = true;
        networking.wireguard.interfaces.wg0 = {
          ips = [ "10.100.0.1/24" ];
          listenPort = 51820;

          privateKeyFile = config.sops.secrets.wg-ignorant-private.path;

          # NOTE: `networking.nat` already installs exactly these MASQUERADE
          # rules for `internalInterfaces`. Kept verbatim from the old module;
          # delete both blocks if you want the redundant rules gone.
          postSetup = ''
            ${pkgs.iptables}/bin/iptables -t nat -A POSTROUTING \
              -s 10.100.0.100/24 -o eth0 -j MASQUERADE
          '';
          postShutdown = ''
            ${pkgs.iptables}/bin/iptables -t nat -D POSTROUTING \
              -s 10.100.0.0/24 -o eth0 -j MASQUERADE
          '';

          peers = [
            {
              publicKey = "xm4+XVgr8A6KgiqQbgRrJr4KJcSC//lUjcIkaif8aXE=";
              allowedIPs = [ "10.100.0.2/32" ];
            }
            {
              publicKey = "OAIZPW+WS0iCvkWxeDiMfgS3xFe9O8VKIFjaVzBS1SU=";
              allowedIPs = [ "10.100.0.2/32" ];
            }
            {
              publicKey = "CSk5h/Ip1kR8hnkV/EXo5+EN2x0YMwwnxS6xmrPHBUE=";
              allowedIPs = [ "10.100.0.2/32" ];
            }
          ];
        };
      };
  };
}

