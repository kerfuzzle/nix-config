{
  pkgs,
  config,
  lib,
  ...
}:
let
  cfg = config.hostConfig.nvidia;
  mkBusIdOption =
    name:
    (lib.mkOption {
      example = "0000:01:00.0";
      type = lib.types.str;
      default = "";
      description = "BDF PCI bus ID for ${name} GPU, obtained with `nix shell nixpkgs#pciutils -c lspci -d ::03xx";
    });
in
{
  options.hostConfig.nvidia = {
    enable = lib.mkEnableOption "nvidia GPU support";
    beta = lib.mkEnableOption "nvidia beta drivers";
    hybrid = {
      enable = lib.mkEnableOption "support for hybrid graphics in laptops";
      nvidiaBdfBusId = mkBusIdOption "nvidia";
      intelBdfBusId = mkBusIdOption "intel";
      amdBdfBusId = mkBusIdOption "amd";
    };
  };

  config = lib.mkIf cfg.enable {
    # User space drivers are still proprietary
    allowedUnfreePkgs = [
      "nvidia-x11"
      "nvidia-settings"
      "nvidia-persistenced"
    ];

    services.xserver.videoDrivers = [
      "nvidia"
      "modesetting"
    ];

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.finegrained = true;
      # Open source drivers are now recommened
      open = true;
      # Use beta/stable branch
      package =
        if cfg.beta then
          config.boot.kernelPackages.nvidiaPackages.beta
        else
          # config.boot.kernelPackages.nvidiaPackages.stable;
          # Force update
          config.boot.kernelPackages.nvidiaPackages.mkDriver {
            version = "620.85.02";
            sha256_64bit = "sha256-fk2KHmkMo9S5vVZQ0ZRQuGTvlw600Kizp038uEOV5TQ=";
            sha256_aarch64 = "sha256-h30YwEDEoCJG7wpY3zQ9xgajWTrbn8NCvEnm/Tb4vfI=";
            openSha256 = "sha256-pMAfJikevW482raBJdRBfqMwP9tJemA2znTVJRumPCo=";
            settingsSha256 = "sha256-FNI2CPrH4Bwde4lHH4jiR8veuZLkz9mzJqnYfRRkMws=";
            persistencedSha256 = "sha256-VpnStvOPKS7teaUY3enObBuDSaS4F1p71ZyXBV8T8as=";
          };
      # GUI gpu info tool
      nvidiaSettings = true;
    };
  };
}
