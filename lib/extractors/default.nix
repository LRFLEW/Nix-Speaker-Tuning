{
  pkgs ? import <nixpkgs> { },
}:
pkgs.lib.genAttrs [
  "innoextract"
  "msiextract"
  "sevenzip"
] (name: pkgs.callPackage ./${name}.nix { })
