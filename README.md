# Nix Speaker Tuning

This repository provides Nix and NixOS packages for the [speaker-tuning-to-easyeffects] project, as well as packages and derivation generators for installing tunings system-wide. This project is intended to be used with Nix Flakes, but it does have rudamentary support for nix channels as well.

## How to Use

### Running Scripts Directly

You can directly run the scripts provided by [speaker-tuning-to-easyeffects] using `nix run` and this repository:

```bash
$ # Generate EasyEffects Presets
$ nix run github:LRFLEW/Nix-Speaker-Tuning#dolby_to_easyeffects -- --autoload <XML or Driver Installer>
$ # or Generate a PipeWire Filter-Chain
$ nix run github:LRFLEW/Nix-Speaker-Tuning#dolby_to_pipewire -- <XML or Driver Installer>
```

For simplicity, the rest of this README will just use the command names in place of the full `nix run` command in the examples. If you want to run the commands here verbatim, you can set aliases for these commands.

```bash
$ alias dolby_to_easyeffects='nix run github:LRFLEW/Nix-Speaker-Tuning#dolby_to_easyeffects --'
$ alias dolby_to_pipewire='nix run github:LRFLEW/Nix-Speaker-Tuning#dolby_to_pipewire --'
```

If you don't have nix flakes enabled, and don't wish to enable it, you can clone this repository and use nix-shell to run the scripts instead.

```bash
$ git clone https://github.com/LRFLEW/Nix-Speaker-Tuning.git
$ cd Nix-Speaker-Tuning
$ nix-shell
 $ # Generate EasyEffects Presets
 $ dolby_to_easyeffects --autoload <XML or Driver Installer>
 $ # or Generate a PipeWire Filter-Chain
 $ dolby_to_pipewire <XML or Driver Installer>
```

### Installing PipeWire Filter-Chains or EasyEffects Templates System-Wide on NixOS

To determine which device package you should use, you need to first identify the model of the device, then determine which tuning ID your device uses. For this example, let's assume you're using a Framework 13 Pro (Ultra Series 3). To check your tuning ID, use can use the `--speaker-info` option and check the "HDA codecs" section. The ID will be in the for of `dev-XXXX-subsys-YYYYYYYY`, where the X's are the last four digits of the Vendor ID, and the Y's are the "codec sybsystem". Below is an example of the output expected for a subdev ID of `dev-0285-subsys-F111000F`:

```bash
$ dolby_to_pipewire --speaker-info
...
=== HDA codecs ===
  Realtek ALC285 — Vendor: 0x10EC0285  Codec subsystem: 0xF111000F
...
```

From here, adding the tunings to your system config depends on whether you are using flakes for your system config:

#### Flakes System Config

If your system config uses flakes, then you can use the sample config below to add this project as a flake input and select the packages based on your system architecture:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-speaker-tuning = {
      url = "github:LRFLEW/Nix-Speaker-Tuning";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { nixpkgs, framework-settings, ... }: {
    nixosConfigurations = {
      yourHost = nixpkgs.lib.nixosSystem {
        modules = [
          ({ config, ... }:
          let
            speaker-tuning-packages = nix-speaker-tuning.packages.${pkgs.stdenv.hostPlatform.system};
          in
          {
            # put your speaker tunings here (see "Installing the Tuning Package" below)
          })
          # rest of your system configuration here
        ];
      };
    };
  };
}
```

#### Nix-Channel System Config

If you're using channels instead, you first need to add this project as a channel to your system.

```bash
$ sudo nix-channel --add https://github.com/LRFLEW/Nix-Speaker-Tuning/archive/main.tar.gz nix-speaker-tuning
$ sudo nix-channel --update
```

Then you can add the packages to your system in `configuration.nix`.

```nix
{ config, pkgs, ... }:
let
  nix-speaker-tuning = import <nix-speaker-tuning> { inherit pkgs; };
  speaker-tuning-packages = nix-speaker-tuning.packages;
in
{
  # put your speaker tunings here (see "Installing the Tuning Package" below)
  # rest of your system configuration here
}
```

#### Installing the Tuning Package

To add your speaker tunings, select your device and subsystem under, and add it to the appropriate environment or service option, depending on whether you want to install the EasyEffects templates or PipeWire filter-chain. Below is an example for a Framework 13 Pro (Ultra Series 3) with a subsystem of `F111000F`:

```nix
# To add the PipeWire filter-chain to the system, add them to the PipeWire service
services.pipewire.configPackages = [
  speaker-tuning-packages.pipewire-configs.framework-13-pro-ultra-series-3.dev-0285-subdev-F111000F
];
# If you device uses `speaker-port-hook = true`, additionally add this to
# automiatically disable the tunings when headphones are connected:
services.pipewire.wireplumber.extraConfig = [
  speaker-tuning-packages.pipewire-configs.framework-13-pro-ultra-series-3.dev-0285-subdev-F111000F.wireplumber
];
# To install the EasyEffects templates, simply add them to your system environment
# (NOTE: These will appear under the "Community" tab of the presets window)
environment.systemPackages = [
  speaker-tuning-packages.easyeffects-configs.framework-13-pro-ultra-series-3.dev-0285-subdev-F111000F
];
```

**Note:** It's not recommended to install both the EasyEffects templates and PipeWire filter-chain at the same time. It's recommended you chose one or the other, and only add that one to your system.

If you want to make any adjustments to the tunings, such as switching the variant or enabling an additional filter, you can use `overrideAttrs` on the config package to set the values you want. For example:

```nix
speaker-tuning-packages.pipewire-configs.framework-13-pro-ultra-series-3.dev-0285-subdev-F111000F.overrideAttrs {
  variant = "detailed";
  enable-filters = [ "virtual-bass" ];
};
```

### Generating New Device Configs

This project provides its own mkDerivation extensions under `lib.<system>.generators` (or `lib.generators` when using this as a channel) to simplify the process of adding a speaker tuning to your system config that isn't currently provided by this project directly. To utilize these generators, you need to find the XML file for your speakers, and, if you're using the PipeWire config generator, the sink label for the speakers as well.

To get the sink label, you can use `dolby_to_pipewire --doctor` on the system and check the "Output ports" section. Below is an example output indicating a sink label of `alsa_output.pci-0000_00_1f.3.analog-stereo`:

```bash
$ dolby_to_pipewire --doctor
...
=== Output ports (PipeWire; * is active) ===
  alsa_output.pci-0000_00_1f.3.analog-stereo
    * analog-output-speaker (speaker)
      analog-output-headphones (headphones, not available)
...
```

Note that this example output lists two "ports" below the sink label as well. If your device also lists two or more ports, then you'll want to add `speaker-port-hook = true` to your final derivation, and otherwise either set it to false or don't define it to leave it as default.

To get the XML file, it's recommended to extract them from an OEM driver installer. If you can get a permalink to download the driver installer from the OEM's website, you can use `pkgs.fetchurl` to download it as part of the final derivation build process. To extract the tuning, you'll most likely need one of [_7zz], [innoextract], or [msitools]. See [Extracting the XML] in the upstream documentation for more information on how to do this.

Ideally, you should identify the relative path of the desired XML file within the installer, and then use the derivation templates in `lib.<system>.extractors` (or `lib.extractors` when using this as a channel) to extract the XML as part of the derivation build process. If you can't get this to work for any reason (eg. can't get a permalink to download the installer, the installer uses an unsupported installer type, etc.), you can simply include the XML file (potentially copied from an existing Windows install) into your system config directory along side your nix files and reference it with a relative path.

With all of this information, you can create a derivation that generates the configs. The generators use the `src` attribute for the XML file and the `sink` attribute to set the sink label. Below is an example of how to create a config derivation:

```nix
let
  # If using this as a flake:
  tuning-lib = nix-speaker-tuning.lib.${pkgs.stdenv.hostPlatform.system};
  # If using this as a channel:
  nix-speaker-tuning = import <nix-speaker-tuning> { inherit pkgs; };
  tuning-lib = nix-speaker-tuning.lib;
in
# Replace with generators.easyeffects-config for EasyEffects
tuning-lib.generators.pipewire-config {
  devname = "framework-13-pro-ultra-series-3";
  sink = "alsa_output.pci-0000_00_1f.3.analog-stereo";
  # Set to true if your sink device has multiple ports
  speaker-port-hook = true;

  src = tuning-lib.extractors.sevenzip {
    src = pkgs.fetchurl {
      url = "https://downloads.frame.work/driver/Framework_Laptop_13_Intel_Core_Ultra_Series3_driver_bundle_W11_v101_2026_06_05.exe";
      hash = "sha256-MldDaPzaX/OmqfZKHC9ZOWLNRInmOT7irrqmCXlJut8=";
    };
    path = "18_Dolby_3.30904.943.0/ext_realtek_framework/ext_framework_AIO_rtk_24h2_25h2_v11.520.1207.27/DEV_0285_SUBSYS_F111000F_PCI_SUBSYS_000FF111.xml";
  };
  # Alternatively, you can copy the XML file along side this nix file and reference it as a relative path:
  # src = ./DEV_0285_SUBSYS_F111000F_PCI_SUBSYS_000FF111.xml
}
```

#### Contributing New Device Configs to This Project

If you get your device working with this project, I would very much appreciate you contributing your findings to this project for other people to be able to use. You may contribute either by opening an issue report or a pull request on this project with your findings.

For a issue report, please include all the information required to identify the device type and reproduce the configs, including:

* The device's manufacturer and model
* A link to where on the manufacturer's website you can download the drivers for your model
* The sink label for your device and whether there are multiple ports for the sink label
* Any issues you may have encountered that requires attention or changes to how the derivation is defined
* Optionally, any nix code you have tested for creating the device derivations

For a pull request, I request that you match the current structure of the project, including using `lib.util.genTunings` to reduce the repetition with multiple tuning files. For this, I recommend checking out how the existing devices are defined in `packages/devices` here, and matching that style. Additionally, I want to avoid  including any tuning files directly in this project to avoid potential legal issues. If in doubt, feel free to just make an issue report instead.

[speaker-tuning-to-easyeffects]: https://github.com/antoinecellerier/speaker-tuning-to-easyeffects
[_7zz]: https://search.nixos.org/packages?channel=unstable&query=_7zz#show=_7zz
[innoextract]: https://search.nixos.org/packages?channel=unstable&query=innoextract#show=innoextract
[msitools]: https://search.nixos.org/packages?channel=unstable&query=msitools#show=msitools
[Extracting the XML]: https://github.com/antoinecellerier/speaker-tuning-to-easyeffects/blob/master/docs/getting-the-xml.md
