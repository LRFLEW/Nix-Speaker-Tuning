{
  _7zz,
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
        '${lib.getExe _7zz}' e '${src}' '${path}'
        mv '${builtins.baseNameOf path}' "$out"
      '';
    };
}
