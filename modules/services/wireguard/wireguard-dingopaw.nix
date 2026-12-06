# modules/aspects/wireguard.nix  (auto-loaded by import-tree)
{
  den,
  lib,
  ...
}: let
  secretsFile = ./wireguard-secrets.yaml; # path is relative to THIS file — bump if you move it

  peerKeys = {
    ignorant = "xm4+XVgr8A6KgiqQbgRrJr4KJcSC//lUjcIkaif8aXE=";
    jaduff = "OAIZPW+WS0iCvkWxeDiMfgS3xFe9O8VKIFjaVzBS1SU=";
    dingopaw = "CSk5h/Ip1kR8hnkV/EXo5+EN2x0YMwwnxS6xmrPHBUE=";
    carnifex = "RFtfHLRm5VmlEE2m8ONl33xTv/A3p/RNVqgJwwsn0FQ=";
  };

  # names of every sops secret the old module declared
  secretNames =
    lib.concatMap (n: ["wg-${n}-private" "wg-${n}-public"]) (lib.attrNames peerKeys)
    ++ ["wg-psk"];

  mkSecret = _: {
    sopsFile = secretsFile;
    owner = "jaduff";
    mode = "0400";
  };
in {
  den.aspects.wireguard.nixos = {config, ...}: {
    sops.secrets = lib.genAttrs secretNames mkSecret;

    networking = {
      # NAT so the tunnel can be used as a VPN gateway
      nat = {
        enable = true;
        externalInterface = "end0";
        internalInterfaces = ["wg0"];
      };

      firewall.allowedUDPPorts = [51820];

      wireguard = {
        enable = true;

        interfaces.wg0 = {
          ips = ["10.100.0.1/24"];
          listenPort = 51820;
          privateKeyFile = config.sops.secrets.wg-dingopaw-private.path;

          peers = [
            # ignorant
            {
              publicKey = peerKeys.ignorant;
              allowedIPs = ["10.100.0.2/32"];
            }
            # jaduff
            {
              publicKey = peerKeys.jaduff;
              allowedIPs = ["10.100.0.3/32"];
            }
            # dingopaw
            {
              publicKey = peerKeys.dingopaw;
              presharedKeyFile = config.sops.secrets.wg-psk.path;
              allowedIPs = ["10.100.0.4/32"];
            }
            # carnifex
            {
              publicKey = peerKeys.carnifex;
              presharedKeyFile = config.sops.secrets.wg-psk.path;
              allowedIPs = ["10.100.0.5/32"];
            }
          ];
        };
      };
    };
  };
}

