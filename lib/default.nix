{
  pkgs ? import <nixpkgs> { },
}:
{
  util = import ./util.nix { inherit pkgs; };
  extractors = import ./extractors { inherit pkgs; };
  generators = import ./generators { inherit pkgs; };
}
