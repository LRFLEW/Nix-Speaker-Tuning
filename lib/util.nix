{
  pkgs ? import <nixpkgs> { },
}:
let
  swapSubsys = subsys: "${builtins.substring 4 4 subsys}${builtins.substring 0 4 subsys}";
in
rec {
  tuningIdToFile =
    tuning: "DEV_${tuning.dev}_SUBSYS_${tuning.subsys}_PCI_SUBSYS_${swapSubsys tuning.subsys}.xml";
  tuningIdToName = tuning: "dev-${tuning.dev}-subsys-${tuning.subsys}";

  genTunings =
    config-generator: attrs:
    pkgs.lib.genAttrs' attrs.tunings (
      tuning:
      pkgs.lib.nameValuePair (tuningIdToName tuning) (
        config-generator (
          (builtins.removeAttrs attrs [
            "extractor"
            "pathPrefix"
            "src"
            "tunings"
          ])
          // {
            src = attrs.extractor {
              src = attrs.src;
              path = attrs.pathPrefix + (tuningIdToFile tuning);
            };
            tuningname = tuningIdToName tuning;
          }
        )
      )
    );

  # More flexible alternative that may be useful in the future
  genTunings' =
    config-generator: attrs:
    pkgs.lib.mapAttrs' (
      id: tuning:
      pkgs.lib.nameValuePair (tuningIdToName tuning) (
        config-generator ((builtins.removeAttrs attrs [ "tunings" ]) // tuning // { tuningname = id; })
      )
    ) attrs.tunings;
}
