{
  pkgs ? import <nixpkgs> { },
}:
{
  packages = import ./packages { inherit pkgs; };
  lib = import ./lib { inherit pkgs; };
}
