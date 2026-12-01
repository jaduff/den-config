{ den, ... }:
let
  defaultServers = [ "ntp-per.aussiebroadband.com.au" ];

  defaultFallbacks = [
    "0.au.pool.ntp.org"
    "1.au.pool.ntp.org"
    "2.au.pool.ntp.org"
    "3.au.pool.ntp.org"
  ];
in
{
  den.aspects.services.time-sync =
    { host, ... }:
    let
      cfg = host.time or { };
      daemon = cfg.daemon or "chrony";
      servers = cfg.servers or defaultServers;
      fallbacks = cfg.fallbacks or defaultFallbacks;
      useChrony = daemon == "chrony";
      useTimesyncd = daemon == "timesyncd";
    in
    {
      meta.description = "Discipline the clock against a Perth NTP source";

      nixos =
        { lib, ... }:
        {
          # keep the global list honest for every other NTP consumer
          networking.timeServers = servers ++ fallbacks;

          services.chrony =
            { enable = useChrony; }
            // lib.optionalAttrs useChrony {
              servers = servers ++ fallbacks;
            };

          services.timesyncd =
            { enable = useTimesyncd; }
            // lib.optionalAttrs useTimesyncd {
              servers = servers;              # -> NTP=
              fallbackServers = fallbacks;    # -> FallbackNTP=  (was: inherit fallbackServers)
            };

          time.timeZone = lib.mkDefault "Australia/Perth";
        };
    };
}

