{
  pkgs ? import <nixpkgs> { },
  lib ? import ../lib { inherit pkgs; },
}:
rec {
  speaker-tuning-to-easyeffects = pkgs.callPackage ../speaker-tuning-to-easyeffects.nix { };
  default = speaker-tuning-to-easyeffects;

  pipewire-configs = import ./devices {
    inherit pkgs lib;
    config-generator = lib.generators.pipewire-config;
  };
  easyeffects-configs = import ./devices {
    inherit pkgs lib;
    config-generator = lib.generators.easyeffects-config;
  };
}
