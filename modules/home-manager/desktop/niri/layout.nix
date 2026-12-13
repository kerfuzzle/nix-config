{ config, ... }:
{
  wayland.windowManager.niri.settings.layout = with config.lib.stylix.colors.withHashtag; {
    border = {
      active-color = base0D;
      urgent-color = base08;
      width = 2;
    };
    focus-ring.off = { };
    gaps = 5;
    struts = {
      left = 10;
      right = 10;
      top = 4;
      bottom = 4;
    };
  };
}
