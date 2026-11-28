{
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    ../../gui/disk-config.nix
    ../../base/configuration.nix
    ../../gui/gui.nix
  ];

  # boot
  boot.loader.limine.secureBoot.enable = true;
  
  # réseau
  networking = {
    hostName = "workstation";
    nameservers = [ "1.1.1.1" ];
    networkmanager = {
      enable = true;
      wifi.powersave = true;
    };
    useDHCP = false;
    dhcpcd.enable = false;
    extraHosts =
      "
        192.168.1.201 gitea.lan
        192.168.1.201 technitium.lan
      ";
  };

  # display manager
  services.displayManager.ly = {
    enable = true;
    settings = {
      bigclock = "en";
      clock = "%c";
      animation = "dur_file";
      dur_file_path = "/home/teth-io/ownCloud/Personal/Images/blackhole-smooth-240x67.dur";
      full_color = "true";
    };
  };

  ## Hardware_video_acceleration, xf68 pour xserver, lib 32 pour steam et overcloking du gpu
  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware = {
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        rocmPackages.clr.icd
      ];
      enable32Bit = true;
    };
    amdgpu.overdrive.enable = true;
    cpu.amd.updateMicrocode = true;
  };

  # règles udev pour openrgb
  services.hardware.openrgb.enable = true;

  # openrazer (driver pour la souris)
  #hardware.openrazer.enable = true;
  
  # extra packages
  environment.systemPackages = with pkgs; [
    lutris
    protonplus
    gamescope
    openrazer-daemon
    (btop.override { rocmSupport = true; })
    protontricks
  ];

  environment.sessionVariables = {
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
  };

  # LACT
  services.lact.enable = true;
  
  # steam
  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraEnv = {
        GAMEMODERUN = "1";
        PROTON_USE_NTSYNC = "1";
        PROTON_ENABLE_WAYLAND = "1";
      };
    };
  };

  # gamemode
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        reaper_freq = 5;
        #desiredgov inutile, system par defaut en performance
        #softrealtime = "auto"; #besoin de SCHED_ISO qui n'a jamais ete upstream
        renice = 10;
        ioprio = 0;
        disable_splitlock = 1;
      };
#     gpu = {
#       apply_gpu_optimisations = "accept-responsibility";
#       gpu_device = 0;
#       amd_performance_level = "high";
#     };
    };
  };
  
  # thermal daemon
  services.thermald.enable = true;

  # NTSYNC Kernel Driver
  boot.kernelModules = [ "ntsync" ];

  # home-manager
  home-manager = {
    backupFileExtension = "hm-backup";
    users.teth-io = import ./workstation-home.nix;
  };

  # ne pas toucher après l'install
  system.stateVersion = "26.05";
}
