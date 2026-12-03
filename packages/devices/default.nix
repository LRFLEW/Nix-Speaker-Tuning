{
  pkgs ? import <nixpkgs> { },
  extractors ? (import ../../lib { inherit pkgs; }).extractors,
  config-generator ? (import ../../lib { inherit pkgs; }).generators.pipewire-config-template,
}:
let
  genSybsystems =
    attrs:
    pkgs.lib.mapAttrs' (
      id: subsys:
      pkgs.lib.nameValuePair "subsys-${id}" (
        config-generator ((builtins.removeAttrs attrs [ "subsystems" ]) // subsys // { subsysid = id; })
      )
    ) attrs.subsystems;
in
pkgs.lib.genAttrs [
  "framework-13-pro-ultra-series-3"
] (name: pkgs.callPackage ./${name}.nix { inherit extractors genSybsystems; })
