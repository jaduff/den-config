{ den, inputs, ... }:
let
  unstable = import inputs.unstable {
    system = "x86_64-linux";
    config.allowUnfree = true;
  };
  dmsSettings = {
    showSeconds = true;
    barElevationEnabled = true;
    lockBeforeSuspend = true;
  };
in
{
  den.aspects.desktop.dms = _: {
    nixos = {
      programs.dux-shell = {
        enable = true;
        package = unstable.dux-shell;
        systemd = {
          enable = true;
          restartIfChanged = true;
          target = "niri.service";
        };
      };

      programs.dux-files = {
        enable = true;
        systemd = {
          enable = true;              # default false — without this there is no service
          target = "niri.service";    # requires niri via niri-session
          restartIfChanged = true;
        };
        portal.enable = true;
      };

      # module has no portal.preferred / portal.desktop — do it by hand
      xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];

      xdg.mime.defaultApplications."inode/directory" = "dev.duxlabs.files.desktop";
    };

    hjem = _: {
      files.".config/dms/config.d/00-nix.json" = {
        text = builtins.toJSON dmsSettings;
        clobber = true;
      };
    };
  };
}

