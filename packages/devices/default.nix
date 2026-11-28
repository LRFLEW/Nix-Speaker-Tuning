{
  pkgs ? import <nixpkgs> { },
  config-template ? (import ../../generators { inherit pkgs; }).pipewire-config-template,
  extractors ? import ../extractors { inherit pkgs; },
}:
let
  genSybsystems =
    attrs:
    pkgs.lib.mapAttrs' (
      id: subsys:
      pkgs.lib.nameValuePair "subsys-${id}" (
        config-template ((builtins.removeAttrs attrs [ "subsystems" ]) // subsys // { subsysid = id; })
      )
    ) attrs.subsystems;
in
pkgs.lib.genAttrs [
  "framework-13-pro-ultra-series-3"
] (name: pkgs.callPackage ./${name}.nix { inherit extractors genSybsystems; })
