# llama.cpp aspect: CUDA build, no service, no pinned model.
#
# Nothing starts on its own — there is deliberately no systemd unit here.
# `llama-server` is a wrapper that sets the env the old shellHook set and
# then execs the real binary; the model stays a runtime argument.
{ den, ... }:
{
  den.aspects.apps.llama-cpp =
    { host, ... }:
    let
      cfg = host.llama-cpp or { };
      # null -> "$PWD/models" resolved at launch, like the shellHook did.
      cacheDir = cfg.cacheDir or null;
      driverLib = cfg.driverLib or "/run/opengl-driver/lib";
    in
    {
      meta.description = "CUDA llama.cpp, launched on demand";

      nixos =
        { pkgs, lib, ... }:
        let
          llama = pkgs.llama-cpp.override { cudaSupport = true; };

          cacheExpr = if cacheDir == null then "$PWD/models" else toString cacheDir;

          # $PWD only exists at invocation time, so the cache path is
          # interpolated by the wrapper rather than baked into the store path.
          llama-server = pkgs.writeShellApplication {
            name = "llama-server";
            runtimeInputs = [ llama pkgs.curl ];
            text = ''
              export LD_LIBRARY_PATH=${driverLib}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
              export LLAMA_CACHE="${cacheExpr}"
              exec ${lib.getExe' llama "llama-server"} "$@"
            '';
          };
        in
        {
          # hiPrio so the wrapper wins the bin/llama-server collision while
          # llama-cli, llama-bench, ... from the real package stay available.
          environment.systemPackages = [
            llama
            pkgs.curl
            (lib.hiPrio llama-server)
          ];

          # /run/opengl-driver/lib only exists if this is on.
          hardware.graphics.enable = lib.mkDefault true;
        };
    };
}

