{
  fetchFromGitHub,
  lib,
  python3Packages,

  _7zz,
  alsa-utils,
  innoextract,
  lilv,
  msitools,
  procps,
}:
let
  tools = [
    _7zz
    alsa-utils
    innoextract
    lilv
    msitools
    procps
    # Additional optional dependencies that may be referenced at runtime:
    #   easyeffects
    #   flatpak
    #   glib
    #   pipewire
    #   systemd
    #   wireplumber
    # These are used based on what's installed to the running system,
    # so it's better to reference them via the current system environment.
  ];
in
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

  # Update tool environment to search the specific nix store paths with the tools
  postPatch = ''
    cat >> lib/tool_env.py <<EOF

    def path() -> str:
        sys_path = os.getenv("PATH", default="")
        nix_path = "${lib.concatMapStringsSep ":" (pkg: "${pkg}/bin") tools}"
        return nix_path if sys_path == "" else f"{nix_path}:{sys_path}"
    EOF
    sed -i 's$shutil.which(name)$shutil.which(name, path=path())$' lib/tool_env.py
    sed -i 's$env = c_locale()$env = c_locale() | { "PATH": path() }$' lib/tool_env.py
  '';

  meta = {
    description = "Convert OEM Dolby Atmos speaker tuning data to EasyEffects presets or PipeWire filter-chains for Linux";
    homepage = "https://github.com/antoinecellerier/speaker-tuning-to-easyeffects";
    changelog = "https://github.com/antoinecellerier/speaker-tuning-to-easyeffects/blob/master/CHANGELOG.md";
    license = with lib.licenses; mit;
    # It's ambiguous what the "main program" is, so don't include mainProgram
  };
})
