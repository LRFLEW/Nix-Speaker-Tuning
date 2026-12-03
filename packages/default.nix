{
  pkgs ? import <nixpkgs> { },
}:
let
  lib = import ../lib { inherit pkgs; };
in
rec {
  speaker-tuning-to-easyeffects = pkgs.callPackage ../speaker-tuning-to-easyeffects.nix { };
  default = speaker-tuning-to-easyeffects;

  pipewire-configs = import ./devices {
    inherit pkgs;
    inherit (lib) extractors;
    config-generator = lib.generators.pipewire-config;
  };
  easyeffects-configs = import ./devices {
    inherit pkgs;
    inherit (lib) extractors;
    config-generator = lib.generators.easyeffects-config;
  };
}
