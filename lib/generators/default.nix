{
  pkgs ? import <nixpkgs> { },
}:
let
  speaker-tuning-to-easyeffects = pkgs.callPackage ../../speaker-tuning-to-easyeffects.nix { };
in
pkgs.lib.genAttrs [
  "easyeffects-config"
  "pipewire-config"
] (name: pkgs.callPackage ./${name}.nix { inherit speaker-tuning-to-easyeffects; })
