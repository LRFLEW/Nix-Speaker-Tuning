{
  msitools,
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
        '${lib.getExe' msitools "msiextract"}' '${src}'
        mv '${path}' "$out"
      '';
    };
}
