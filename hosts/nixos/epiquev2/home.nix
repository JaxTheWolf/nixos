{
  pkgs,
  lib,
  config,
  ...
}: let
  MangoHudConf = ''
    toggle_fps_limit=F1
    legacy_layout=false
    pci_dev=0:2d:00.0
    cpu_stats
    graphs=cpu_load
    cpu_temp
    cpu_power
    cpu_mhz
    cpu_load_change
    cpu_color=DE0835
    cpu_text=R7 5800X
    gpu_stats
    graphs=gpu_load
    gpu_temp
    gpu_core_clock
    gpu_mem_clock
    gpu_power
    gpu_text=GPU
    gpu_name
    io_read
    io_write
    io_color=D8D8D8
    swap
    vram
    vram_color=DE0835
    ram
    ram_color=DE0835
    fps
    engine_version
    engine_color=950524
    gpu_color=DE0835
    vulkan_driver
    vkbasalt
    gpu_fan
    wine_color=950524
    frame_timing=1
    frametime_color=DE0835
    throttling_status
    media_player_color=950524
    table_columns=3
    background_alpha=0.4
    font_size=19
    background_color=020202
    position=top-left
    text_color=D8D8D8
    round_corners=4
    toggle_hud=Shift_R+F12
    toggle_logging=Shift_L+F2
    upload_log=F5
    output_folder=${config.home.homeDirectory}
    media_player_name=spotify
  '';

  brightnessScript = ''
    #! /usr/bin/env nix
    #! nix shell nixpkgs#bash --command bash

    case $1 in
      full)
        sub="255"
      ;;
      zero)
        sub="0"
      ;;
      inc)
        sub="+ 25"
      ;;
      dec)
        sub="- 25"
      ;;
      *)
        echo "No action"
    esac

    ddcutil --skip-ddc-checks --noverify setvcp -d 1 10 $sub & \
    ddcutil --skip-ddc-checks --noverify setvcp -d 2 10 $sub
  '';

  setOpenRgbProfile = import ./openrgb-init.nix {inherit pkgs lib;};
  inherit (setOpenRgbProfile) schedules orgbScript;
in {
  programs = {
    btop = {
      settings.cpu_sensor = "zenmonitor/Tdie";
    };

    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-backgroundremoval
        obs-gstreamer
        obs-pipewire-audio-capture
        obs-vaapi
        obs-vkcapture
        wlrobs
      ];
    };
  };

  home = {
    file.".local/bin/brightness" = {
      text = brightnessScript;
      executable = true;
    };
    sessionVariables = {
      PROTON_ENABLE_WAYLAND = 1;
      XCURSOR_SIZE = lib.mkForce "48";
    };
    pointerCursor.x11.enable = lib.mkForce false;
  };

  xresources.properties = {
    "Xcursor.size" = 48;
  };

  xdg.configFile = {
    "MangoHud/MangoHud.conf".text = MangoHudConf;

    "autostart/01-zenmonitor.desktop".source = "${pkgs.zenmonitor}/share/applications/zenmonitor.desktop";

    "autostart/01-openrgb.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=OpenRGB
      Exec=${pkgs.openrgb-with-all-plugins}/bin/openrgb --startminimized
      Terminal=false
      X-GNOME-Autostart-enabled=true
    '';

    "autostart/03-steam.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Steam
      Exec=steam -silent
      Icon=steam
      Terminal=false
      X-GNOME-Autostart-enabled=true
    '';

    "autostart/04-set-orgb-profile.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=OpenRGB Init Profile
      Exec=${orgbScript}
      X-GNOME-Autostart-enabled=true
    '';
  };

  dconf.settings = {
    "org/gnome/shell/extensions/dash-to-dock" = {
      preferred-monitor-by-connector = "DP-2";
    };
  };

  systemd.user = {
    services = lib.listToAttrs (map (s:
      lib.nameValuePair "openrgb-${s.name}" {
        Unit.Description = "Apply OpenRGB profile: ${s.profile}";
        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.openrgb-with-all-plugins}/bin/openrgb -p ${s.profile}";
        };
      })
    schedules);

    timers = lib.listToAttrs (map (s:
      lib.nameValuePair "openrgb-${s.name}" {
        Unit.Description = "Timer for OpenRGB profile: ${s.profile}";
        Timer = {
          OnCalendar = s.time;
          Persistent = true;
        };
        Install.WantedBy = ["timers.target"];
      })
    schedules);
  };
}
