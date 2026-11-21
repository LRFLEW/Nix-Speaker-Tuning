{
  callPackage,
  lib,
  stdenvNoCC,

  speaker-tuning-to-easyeffects ? callPackage ./speaker-tuning-to-easyeffects.nix { },
}:
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;
  excludeDrvArgNames = [
    "devname"
    "subsysid"
    "sink"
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
      enable-filters ? [ ],
      disable-filters ? [ ],
      ...
    }@attrs:
    attrs
    // {
      name = "${devname}-${subsysid}-easyeffects-tuning";

      buildCommand = ''
        ${lib.getExe' speaker-tuning-to-easyeffects "dolby_to_easyeffects"} \
          --no-reload --skip-ee-check --skip-closing --no-color \
          --output-dir "$out/share/easyeffects/output/${devname}-tuning" \
          --irs-dir "$out/share/easyeffects/irs/${devname}-tuning" \
          ${lib.concatMapStringsSep " " (filter: "--enable ${filter}") enable-filters} \
          ${lib.concatMapStringsSep " " (filter: "--disable ${filter}") disable-filters} \
          ${finalAttrs.src}
      '';
    };
}
