{
  innoextract,
  lib,
  stdenvNoCC,
}:
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;
  excludeDrvArgNames = [ ];
  extendDrvArgs =
    finalAttrs:
    {
      src,
      path,
    }:
    {
      name = builtins.baseNameOf path;
      buildCommand = ''
        '${lib.getExe innoextract}' '${src}' -I '${path}'
        mv '${path}' "$out"
      '';
    };
}
