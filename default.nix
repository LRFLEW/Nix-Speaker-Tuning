{
  pkgs ? import <nixpkgs> { },
}:
{
  packages = import ./packages;
  generators = import ./generators;
}
