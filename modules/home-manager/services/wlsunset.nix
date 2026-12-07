{
  config,
  lib,
  ...
}:
let
  cfg = config.homeConfig.wlsunset;
in
{
  options.homeConfig.wlsunset = {
    enable = lib.mkEnableOption "wlsunset, Wayland blue-light filter";
    sunsetTime = lib.mkOption {
      description = "Time to enable the blue light filter";
      type = lib.types.str;
      example = "21:00";
    };
    sunriseTime = lib.mkOption {
      description = "Time to disable the blue light filter";
      type = lib.types.str;
      example = "6:00";
    };
  };

  config.services.wlsunset = lib.mkIf cfg.enable {
    enable = true;
    sunrise = cfg.sunriseTime;
    sunset = cfg.sunsetTime;
    temperature.night = 3500;
  };
}
