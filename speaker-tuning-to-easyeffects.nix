{
  fetchFromGitHub,
  fetchpatch2,
  lib,
  python3Packages,

  _7zz,
  alsa-utils,
  busybox,
  innoextract,
  lilv,
  msitools,
  pipewire,
  procps,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "speaker-tuning-to-easyeffects";
  version = "2026.11.1";

  src = fetchFromGitHub {
    owner = "antoinecellerier";
    repo = "speaker-tuning-to-easyeffects";
    rev = "v${finalAttrs.version}";
    hash = "sha256-qGfL/dTMQzLntlLf9tH0MV2FX8KvWMAiuT/MU4+BpHg=";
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

  TOOLS_PATH = lib.makeBinPath [
    _7zz
    alsa-utils
    busybox # for dmesg
    innoextract
    lilv
    msitools
    pipewire # for spa-json-dump
    procps
    # Additional optional dependencies may be referenced at runtime from the
    # system environment. Those tools are only needed if they're already used
    # by the system. See lib/tool_env.py's `_SYSTEM_TOOLS` for a list of
    # programs that can be accessed from the system environment.
  ];

  patches = [
    # Add tool_env._TOOLS_PATH to use Custom Search Path for Non-System Tools - #191
    (fetchpatch2 {
      url = "https://patch-diff.githubusercontent.com/raw/antoinecellerier/speaker-tuning-to-easyeffects/pull/191.patch";
      hash = "sha256-DaWe0sFSf5FNN6+Lt6SxMthcCpsqdlWcILMbpItROB0=";
    })
  ];

  # Update the tool environment to search the specific nix store paths for tools
  postPatch = ''
    sed -i "s|@TOOLS_PATH@|$TOOLS_PATH|g" lib/tool_env.py
  '';

  meta = {
    description = "Convert OEM Dolby Atmos speaker tuning data to EasyEffects presets or PipeWire filter-chains for Linux";
    homepage = "https://github.com/antoinecellerier/speaker-tuning-to-easyeffects";
    changelog = "https://github.com/antoinecellerier/speaker-tuning-to-easyeffects/blob/master/CHANGELOG.md";
    license = with lib.licenses; mit;
    # It's ambiguous what the "main program" is, so don't include mainProgram
  };
})
