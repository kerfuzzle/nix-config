{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.hostConfig;
in
{
  imports = [ ./hardware-configuration.nix ];

  services.logind.settings.Login = {
    # Remap power button to lock session
    HandlePowerKey = "lock";
    # Remap lid switch to suspend-then-hibernate
    HandleLidSwitch = "suspend-then-hibernate";
  };

  # Enable bluetooth
  hardware.bluetooth.enable = true;

  # Add udev rules for numworks calculators
  services.udev.packages = with pkgs; [ numworks-udev-rules ];

  # Set hibernate timer for suspend-then-hibernate
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30m";
  };

  # Host specific configuration options, disables/enables config within FLAKE/modules/nixos
  hostConfig = {
    username = "kerfuzzle";
    hostname = "kamabo";

    hyprland = {
      enable = true;
      mainMonitorLeft = false;
      monitors = [
        {
          # Laptop built-in display
          output = "eDP-1";
          # Run at 60Hz to save battery
          # When plugged in its usually a secondary monitor so doesn't need to run at 144hz
          mode = "1920x1080@60";
          position = "0x0";
          scale = 1;
        }
        {
          # External 4K display
          output = "desc:Microstep MAG274UPF CC2H974200553";
          mode = "3840x2160@144";
          # Position to the side of the laptop display when plugged in
          position = if cfg.hyprland.mainMonitorLeft then "-${toString (3840 / 1.5)}x0" else "1920x0";
          # Increase scale so everything isn't tiny
          scale = 1.5;
        }
        # Rule for picking up random monitors
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = 1;
        }
      ];
    };

    sops.enable = true;

    restic.enable = true;

    impermanence = {
      enable = true;
      oldRootCount = 10;
    };

    lanzaboote.enable = true;

    nvidia = {
      enable = true;
      beta = false;
      hybrid = {
        # Use offload hybrid graphics, use `nvidia-offload COMMAND` to run on dGPU
        enable = true;

        # BDF bus IDs obtained from `lspci -d ::03xx' in format `domain:bus:device.function`
        nvidiaBdfBusId = "0000:01:00.0";
        intelBdfBusId = "0000:00:02.0";
      };
    };

    droidcam.enable = true;

    iosSupport.enable = true;

    graphicsTablet.enable = false;

    # For theming in system level programs
    theming = {
      enable = true;
      stylix.enable = true;
      base16.name = "catppuccin-frappe";
    };

    gaming = {
      steam.enable = true;
      gamemode.enable = true;
    };

    tailscale = {
      enable = true;
      devices = import (lib.custom.configRoot + /resources/tailscale-devices.nix);
    };

    smbClient = {
      enable = true;
      shares = [
        {
          name = "kerfuzzle-nas";
          # Uses tailscale ip
          device = "//${config.hostConfig.tailscale.devices.inkline.ipv4}/kerfuzzle-nas";
        }
      ];
    };

    networkmanager = {
      enable = true;
      standardWirelessNetworks = [
        "home"
        "tether"
        "cafe"
        "flat"
      ];
      eapWirelessNetworks = [
        "ducks"
      ];
    };

    batteryControl = {
      enable = true;
      chargeLimit = 100;
    };
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  # DON'T CHANGE APART FROM BEFORE A FRESH INSTALL!!!
  system.stateVersion = "25.05"; # Did you read the comment?
}
