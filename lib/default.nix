{
  pkgs ? import <nixpkgs> { },
}:
{
  extractors = import ./extractors { inherit pkgs; };
  generators = import ./generators { inherit pkgs; };
}
