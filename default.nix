{
  pkgs ? import <nixpkgs> { },
}:
rec {
  lib = import ./lib { inherit pkgs; };
  packages = import ./packages { inherit lib pkgs; };
}
