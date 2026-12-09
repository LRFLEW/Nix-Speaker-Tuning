{
  description = "A Flake for Converting OEM Speaker Tunings to PipeWire Filters";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [
          "x86_64-linux"
          "aarch64-linux"
        ] f;
    in
    rec {
      lib = forAllSystems (system: import ./lib { pkgs = import nixpkgs { inherit system; }; });
      packages = forAllSystems (
        system:
        import ./packages {
          lib = lib.${system};
          pkgs = import nixpkgs { inherit system; };
        }
      );
      # Allows for running the script with `nix run`
      # eg. `nix run nix-speaker-tuning#dolby_to_easyeffects -- --doctor`
      apps = forAllSystems (
        system:
        let
          speaker-tuning-to-easyeffects = packages.${system}.speaker-tuning-to-easyeffects;
          lib = (import nixpkgs { inherit system; }).lib;
          forAllApps =
            apps: default: f:
            (builtins.mapAttrs f apps) // { default = f default apps.${default}; };
        in
        forAllApps
          {
            "dolby_to_easyeffects" = "Convert OEM Dolby Atmos speaker tuning data to EasyEffects presets";
            "dolby_to_pipewire" = "Convert OEM Dolby Atmos speaker tuning data to PipeWire filter-chains";
            "ee_to_pipewire" = "Convert EasyEffects presets to PipeWire filter-chains";
          }
          "dolby_to_easyeffects"
          (
            app: description: {
              type = "app";
              program = lib.getExe' speaker-tuning-to-easyeffects app;
              meta = speaker-tuning-to-easyeffects.meta // {
                inherit description;
              };
            }
          )
      );
    };
}
