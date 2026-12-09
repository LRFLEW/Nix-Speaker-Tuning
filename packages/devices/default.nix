{
  pkgs ? import <nixpkgs> { },
  lib ? import ../lib { inherit pkgs; },
  config-generator ? lib.generators.pipewire-config-template,
}:
pkgs.lib.genAttrs
  [
    "framework-13-pro-ultra-series-3"
  ]
  (
    name:
    pkgs.callPackage ./${name}.nix {
      inherit (lib) extractors;
      genTunings = lib.util.genTunings config-generator;
    }
  )
