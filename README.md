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

### Generating New Device Configs



[speaker-tuning-to-easyeffects]: https://github.com/antoinecellerier/speaker-tuning-to-easyeffects
