{ den, ... }:
{
  den.aspects.services.printing = {
    nixos = { pkgs, ... }: {
      services.printing = {
        enable = true;
        drivers = with pkgs; [
          (pkgs.hplip.override { withStaticPPDInstall = true; withQt5 = false; })
          cups-filters ];
      };

      hardware.printers = {
        ensurePrinters = [
          {
            name = "duffprint";
            deviceUri = "socket://192.168.4.39:9100"; # DHCP-reserve this IP
            model = "HP/hp-laserjet_1022n-pcl3.ppd.gz";     # confirm: lpinfo -m | grep -i 1022
            ppdOptions.PageSize = "A4";
          }
        ];
        ensureDefaultPrinter = "duffprint";
      };

      networking.firewall.allowedTCPPorts = [ 9100 ];
    };
  };
}

