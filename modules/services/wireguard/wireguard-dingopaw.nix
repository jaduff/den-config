
{ den, inputs, ... }:
{
  den.aspects.services.wireguard-dingopaw= {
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
          wg-psk = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
          wg-dingopaw-private = {
            sopsFile = ./wireguard-secrets.yaml; 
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
          wg-phone-private= {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
          wg-phone-public = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
        };

        # --- NAT / firewall ----------------------------------------------
        networking.nat = {
          enable = true;
          externalInterface = "end0";
          internalInterfaces = [ "wg0" ];
        };

        networking.firewall.allowedUDPPorts = [ 51820 ];

        # --- WireGuard ----------------------------------------------------
        networking.wireguard.enable = true;
        networking.wireguard.interfaces.wg0 = {
          ips = [ "10.100.0.1/24" ];
          listenPort = 51820;

          privateKeyFile = config.sops.secrets.wg-dingopaw-private.path;

          # NOTE: `networking.nat` already installs exactly these MASQUERADE
          # rules for `internalInterfaces`. Kept verbatim from the old module;
          # delete both blocks if you want the redundant rules gone.
          postSetup = ''
            ${pkgs.iptables}/bin/iptables -t nat -A POSTROUTING \
              -s 10.100.0.100/24 -o end0 -j MASQUERADE
          '';
          postShutdown = ''
            ${pkgs.iptables}/bin/iptables -t nat -D POSTROUTING \
              -s 10.100.0.0/24 -o end0 -j MASQUERADE
          '';

          peers = [
            { publicKey = "rEafT4pDBGfrK4IRHNAZabCcsshpb8YLWoEPkucLcjw=";  # ignorant
              presharedKeyFile = config.sops.secrets.wg-psk.path;
              allowedIPs = [ "10.100.0.2/32" ]; }
            { publicKey = "5N0ifAd7ZY7woclQS9arHErt+zJYnnwKq+MSCD/7yG0=";  # jaduff
              presharedKeyFile = config.sops.secrets.wg-psk.path;
              allowedIPs = [ "10.100.0.3/32" ]; }
            { publicKey = "I8uAvieTpKpptLgHtK9wvjn4YhKm5IxR1Sm8pkaB4zs=";  # dingopaw
              presharedKeyFile = config.sops.secrets.wg-psk.path;
              allowedIPs = [ "10.100.0.4/32" ]; }
            { publicKey = "loe8I+1PhnWNC5QbCDYiSCZNotIz0DhEKB2HPs2xTg4=";  # carnifex
              presharedKeyFile = config.sops.secrets.wg-psk.path;
              allowedIPs = [ "10.100.0.5/32" ]; }
          ];
        };
      };
  };
}

