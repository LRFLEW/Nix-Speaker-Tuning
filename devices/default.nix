{
  pkgs ? import <nixpkgs> { },
  config-template ? pkgs.callPackage ../pipewire-config-template.nix { },
  extractors ? pkgs.callPackage ../extractors { },
}:
pkgs.lib.genAttrs [
  "framework-13-pro"
] (name: pkgs.callPackage ./${name}.nix { inherit config-template extractors; })
