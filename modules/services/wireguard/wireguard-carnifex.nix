# modules/services/wireguard/wireguard-carnifex.nix
{ den, inputs, ... }:
{
  den.aspects.services.wireguard-carnifex = {
    includes = with den.aspects; [ tools.sops-nix ];
    nixos =
      { config, pkgs, lib, ... }:
      {
        sops.secrets = {
          wg-carnifex-private = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
          wg-psk = {
            sopsFile = ./wireguard-secrets.yaml;
            owner = "jaduff";
            mode = "0400";
          };
        };

        networking.wg-quick.interfaces.wg0 = {
          autostart = false;                              # <- the whole point
          address = [ "10.100.0.5/32" ];                  # what dingopaw expects
          privateKeyFile = config.sops.secrets.wg-carnifex-private.path;
          # no listenPort, no NAT, no iptables: carnifex is the dialer

          dns = [ "192.168.4.66" ];
          peers = [{
            publicKey = "I8uAvieTpKpptLgHtK9wvjn4YhKm5IxR1Sm8pkaB4zs=";   # see below
            presharedKeyFile = config.sops.secrets.wg-psk.path;
            endpoint = "dingopaw.link:51820";
            allowedIPs = [
              "10.100.0.0/24"
              "192.168.4.0/24" ];
            persistentKeepalive = 25;
          }];
        };

        environment.shellAliases = {
          wgup   = "sudo systemctl start wg-quick-wg0";
          wgdown = "sudo systemctl stop wg-quick-wg0";
        };
      };
  };
}

