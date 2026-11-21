{
  pkgs ? import <nixpkgs> { },
}:
let
  generators = import ../generators { inherit pkgs; };
in
rec {
  speaker-tuning-to-easyeffects = pkgs.callPackage ../speaker-tuning-to-easyeffects.nix { };
  extractors = import ./extractors { inherit pkgs; };

  pipewire-configs = import ./devices {
    inherit pkgs extractors;
    config-template = generators.pipewire-config-template;
  };
  easyeffects-configs = import ./devices {
    inherit pkgs extractors;
    config-template = generators.easyeffects-config-template;
  };

  default = speaker-tuning-to-easyeffects;
}
