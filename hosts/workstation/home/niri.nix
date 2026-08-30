{
  ...
}:
{
  wayland.windowManager.niri = {
    enable = true;
    settings = {
      prefer-no-csd = true;
      environment = {
        CLUTTER_BACKEND = "wayland";
        DISPLAY = ":0";
        GDK_BACKEND = "wayland,x11";
        MOZ_ENABLE_WAYLAND = "1";
        NIXOS_OZONE_WL = "1";
        QT_QPA_PLATFORM = "wayland;xcb";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        SDL_VIDEODRIVER = "wayland";
        WLR_RENDERER = "vulkan";
        WLR_NO_HARDWARE_CURSORS = "1";
        QS_ICON_THEME = "Papirus-Dark";
        QT_QPA_PLATFORMTHEME = "qt6ct";
        GTK_IM_MODULE = "simple";
        XDG_CURRENT_DESKTOP = "niri";
        XDG_SESSION_DESKTOP = "niri";       
      };
      input = {
        disable-power-key-handling = {};
        focus-follows-mouse._props = {max-scroll-amount = "90%";};
        workspace-auto-back-and-forth = {};
        keyboard.xkb.layout = "fr(latin9)";
      };
      screenshot-path = "~/Pictures/Screenshots/Screenshot-from-%Y-%m-%d-%H-%M-%S.png";
      _children = [
        { output = {
          _args = [ "DP-1" ];
          mode = "3440x1440@144.001";
          };}
        { spawn-at-startup = "owncloud"; }
        { spawn-at-startup = "noctalia"; }
      ];
      gestures.hot-corners.off = {};
      layout = {
        focus-ring.off = {};
        preset-column-widths._children = [
          {proportion = 0.25;}
          {proportion = 0.5;}
          {proportion = 0.75;}
          {proportion = 1.0;}
        ];
        default-column-width = {proportion = 1.0;};
        gaps = 0;
        tab-indicator = {
          hide-when-single-tab = {};
          place-within-column = {};
          position = "left";
          corner-radius = 20.0;
          gap = -12.0;
          gaps-between-tabs = 10.0;
          width = 4.0;
          length._props = {total-proportion = 0.1;};
        };
      };
      hotkey-overlay.skip-at-startup = {};
      binds = {
        "Mod+Left".focus-column-left = {};
        "Mod+Down".focus-workspace-down  = {};
        "Mod+Up".focus-workspace-up  = {};
        "Mod+Right".focus-column-right = {};
        "Mod+Ctrl+Left".set-column-width = "+10%";
        "Mod+Ctrl+Down".set-window-height = "-10%";
        "Mod+Ctrl+Up".set-window-height = "+10%";
        "Mod+Ctrl+Right".set-column-width = "-10%";
        "Mod+Shift+Left".move-column-left = {};
        "Mod+Shift+Right".move-column-right = {};
        "Mod+Shift+Up".move-column-to-workspace-up = {};
        "Mod+Shift+Down".move-column-to-workspace-down = {};
        "Mod+Q".close-window = {};
        "Mod+F".switch-preset-column-width = {};
        "Mod+Shift+F".fullscreen-window = {};
        "Mod+L".spawn-sh = [ "noctalia msg session lock" ];
        "Mod+space".spawn-sh = [ "noctalia msg panel-toggle launcher" ];
        "Mod+Return".spawn = [ "foot" ];
        "Print".spawn-sh = [ "flameshot gui" ];
        "Mod+Print".screenshot-screen = {};
      };
    };
  };
}
