# modules/aspects/ssh.nix
{ den, ... }:
let
  # What counts as "inside my network". Bare RFC1918 + IPv6 ULA/link-local
  # ranges; narrow these to your actual subnets if you want tighter matching.
  lanCidrs = [
    "192.168.4.0/24"
  ];
  lanMatch = builtins.concatStringsSep "," lanCidrs;
in
{
  den.aspects.services.ssh = {
    nixos =
      {
        config,
        lib,
	pkgs,
        ...
      }:
      {
        environment.systemPackages = with pkgs; [ kitty.terminfo ];
        services.openssh = {
          hostKeys = [
            { path = "/etc/ssh/ssh_host_rsa_key"; type = "rsa";   bits = 4096; }
            { path = "/etc/ssh/ssh_host_mldsa44_ed25519_key"; type = "mldsa44-ed25519"; }
          
          ];
          enable = true;

          settings = {
            # MUST stay true. NixOS sets security.pam.services.sshd.unixAuth
            # from this value; false removes pam_unix from the sshd PAM stack
            # and password logins then fail even in a Match block saying yes.
            # The real restriction is the Match blocks below.
            PasswordAuthentication = true;

            # Keyboard-interactive is a second door to the same PAM password
            # check and is NOT governed by PasswordAuthentication. Close it
            # globally, or an off-LAN client can still be prompted for a
            # password via keyboard-interactive.
            KbdInteractiveAuthentication = false;

            PermitRootLogin = "prohibit-password";
            MaxAuthTries = 3;
            LoginGraceTime = 30;

            # Uncomment to pin the account set as well:
            # AllowUsers = [ "jaduff" ];
          };

          extraConfig = ''
            # --- order is load-bearing: first matching block wins ---

            # 1. LAN clients: keys preferred, password allowed as a fallback.
            Match Address ${lanMatch}
              PasswordAuthentication yes

            # 2. Everyone else: public key only.
            #    "Match all" matches unconditionally, so this block is
            #    guaranteed to apply wherever block 1 did not — a typo in
            #    the CIDR list fails closed, not open.
            Match all
              PasswordAuthentication no
          '';
        };

        # Guard the invariant above so a future edit can't quietly
        # reintroduce the PAM trap.
        assertions = [
          {
            assertion = config.services.openssh.settings.PasswordAuthentication == true;
            message = ''
              services.openssh.settings.PasswordAuthentication must remain true.
              NixOS only enables pam_unix for sshd when it is true, so setting it
              to false breaks password login inside the LAN Match block too.
              Restrict password auth with Match blocks instead.
            '';
          }
        ];
      };
  };
}

