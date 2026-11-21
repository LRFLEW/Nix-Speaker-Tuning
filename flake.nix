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
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        rec {
          speaker-tuning-to-easyeffects = pkgs.callPackage ./speaker-tuning-to-easyeffects.nix { };
          extractors = import ./extractors { inherit pkgs; };

          pipewire-configs = import ./devices {
            inherit pkgs extractors;
            config-template = pkgs.callPackage ./pipewire-config-template.nix {
              inherit speaker-tuning-to-easyeffects;
            };
          };
          easyeffects-configs = import ./devices {
            inherit pkgs extractors;
            config-template = pkgs.callPackage ./easyeffects-config-template.nix {
              inherit speaker-tuning-to-easyeffects;
            };
          };

          default = speaker-tuning-to-easyeffects;
        }
      );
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
      generators = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          speaker-tuning-to-easyeffects = packages.${system}.speaker-tuning-to-easyeffects;
        in
        {
          pipewire-config-template = pkgs.callPackage ./pipewire-config-template.nix {
            inherit speaker-tuning-to-easyeffects;
          };
          easyeffects-config-template = pkgs.callPackage ./pipewire-config-template.nix {
            inherit speaker-tuning-to-easyeffects;
          };
        }
      );
    };
}
