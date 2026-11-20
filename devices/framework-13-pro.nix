{
  fetchurl,

  config-template,
  extractors,
}:
config-template {
  devname = "framework-13-pro";
  src = extractors.sevenzip {
    src = fetchurl {
      url = "https://downloads.frame.work/driver/Framework_Laptop_13_Intel_Core_Ultra_Series3_driver_bundle_W11_v101_2026_06_05.exe";
      hash = "sha256-MldDaPzaX/OmqfZKHC9ZOWLNRInmOT7irrqmCXlJut8=";
    };
    path = "18_Dolby_3.30904.943.0/ext_realtek_framework/ext_framework_AIO_rtk_24h2_25h2_v11.520.1207.27/DEV_0285_SUBSYS_F111000F_PCI_SUBSYS_000FF111.xml";
  };
  sink = "alsa_output.pci-0000_00_1f.3.analog-stereo";
  speaker-port-hook = true;
}
