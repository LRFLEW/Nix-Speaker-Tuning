{
  _7zz,
  fetchFromGitHub,
  innoextract,
  lib,
  msitools,
  python3Packages,
}:
let
  tool-path = lib.concatMapStringsSep ":" (pkg: "${pkg}/bin") [
    _7zz
    innoextract
    msitools
  ];
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "speaker-tuning-to-easyeffects";
  version = "2026.11-dev";

  src = fetchFromGitHub {
    owner = "antoinecellerier";
    repo = "speaker-tuning-to-easyeffects";
    rev = "84d9f20a6877614db082651ecbed361ac7e9e8f8";
    hash = "sha256-lxuBg1wb+IIjtQycw9Avw2wSjqV8WlwVrTA3oiYq/tE=";
  };

  pyproject = true;
  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    argcomplete
    numpy
    scipy
    rich
    rich-argparse
  ];

  # Update tool environment to search the specific nix store paths with the tools
  postPatch = ''
    sed -i 's$shutil.which(name)$shutil.which(name, path="${tool-path}")$' lib/tool_env.py
    sed -i 's$env = c_locale()$env = c_locale() | { "PATH": "${tool-path}" }$' lib/tool_env.py
  '';

  meta = {
    description = "Convert OEM Dolby Atmos speaker tuning data to EasyEffects presets or PipeWire filter-chains for Linux";
    homepage = "https://github.com/antoinecellerier/speaker-tuning-to-easyeffects";
    changelog = "https://github.com/antoinecellerier/speaker-tuning-to-easyeffects/blob/master/CHANGELOG.md";
    license = with lib.licenses; mit;
    # It's ambiguous what the "main program" is, so don't include mainProgram
  };
})
