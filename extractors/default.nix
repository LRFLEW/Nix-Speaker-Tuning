{
  pkgs ? import <nixpkgs> { },
}:
pkgs.lib.genAttrs [
  "sevenzip"
] (name: pkgs.callPackage ./${name}.nix { })
