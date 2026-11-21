{
  pkgs ? import <nixpkgs> { },
}:
{
  pipewire-config-template = pkgs.callPackage ./pipewire-config-template.nix { };
  easyeffects-config-template = pkgs.callPackage ./pipewire-config-template.nix { };
}
