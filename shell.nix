{
  pkgs ? import <nixpkgs> { },
}:
pkgs.mkShellNoCC {
  packages = [ (pkgs.callPackage ./speaker-tuning-to-easyeffects.nix { }) ];
}
