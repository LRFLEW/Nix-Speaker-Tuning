{
  calf,
  callPackage,
  lib,
  lsp-plugins,
  stdenvNoCC,

  speaker-tuning-to-easyeffects ? callPackage ../speaker-tuning-to-easyeffects.nix { },
}:
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;
  excludeDrvArgNames = [
    "devname"
    "subsysid"
    "sink"
    "converter"
    "variant"
    "soundwire"
    "speaker-port-hook"
    "enable-filters"
    "disable-filers"
  ];
  extendDrvArgs =
    finalAttrs:
    {
      src,
      devname,
      subsysid,
      sink,
      converter ? speaker-tuning-to-easyeffects,
      variant ? "balanced",
      soundwire ? false,
      speaker-port-hook ? false,
      enable-filters ? [ ],
      disable-filters ? [ ],
      ...
    }@attrs:
    attrs
    // {
      name = "${devname}-${subsysid}-pipewire-tuning";

      outputs = [ "out" ] ++ lib.optional speaker-port-hook "wireplumber";
      buildCommand = ''
        ${lib.getExe' converter "dolby_to_pipewire"} \
          --no-activate --no-validate --no-color --variant ${variant} --target-sink ${sink} \
          --speaker-port-hook ${if speaker-port-hook then "on" else "off"} \
          --pipewire-confd-dir "$out/share/pipewire/pipewire.conf.d" \
          ${lib.optionalString speaker-port-hook ''
            --wireplumber-scripts-dir "$wireplumber/share/wireplumber/scripts" \
            --wireplumber-confd-dir "$wireplumber/share/wireplumber/wireplumber.conf.d" \
          ''} \
          ${lib.concatMapStringsSep " " (filter: "--enable ${filter}") enable-filters} \
          ${lib.concatMapStringsSep " " (filter: "--disable ${filter}") disable-filters} \
          ${finalAttrs.src}
      '';

      passthru = {
        requiredLv2Packages = [
          lsp-plugins
        ]
        ++ lib.optional (soundwire || (builtins.elem "virtual-bass" enable-filters)) calf;
      }
      // (attrs.passthru or { });
    };
}
