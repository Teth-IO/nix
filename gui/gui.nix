{
  pkgs,
  config,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;
  
  nixpkgs.overlays = [
    # skip les check d'openldap qui plante h24
    (_: prev: {
      openldap = prev.openldap.overrideAttrs {
        doCheck = !prev.stdenv.hostPlatform.isi686;
      };
    })
    (final: prev: {
      buildGo125Module = prev.buildGoModule;
    })
  ];

  # kernel
  boot.kernelPackages = pkgs.linuxKernel.packagesFor
    (pkgs.cachyosKernels.linux-cachyos-latest.override {
      lto = "full";
      bbr3 = true;
      processorOpt = "native";
      kcfi = true;
      cpusched = "bore";
    });
  
  # fonts
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      inter
      nerd-fonts.blex-mono
    ];
    fontconfig = {
      defaultFonts = {
        sansSerif = [ "Inter" ];
      };
      antialias = true;
    };
  };

  # BTRFS
  services.btrfs.autoScrub.enable = true;
  services.fstrim.enable = true;

  # bluetooth
  hardware.bluetooth = {
    enable = true;
  };

  # audio
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    #jack.enable = true; deprecated
    pulse.enable = true;
  };

  # user management
  users.mutableUsers = false;
  users.users.teth-io = {
    isNormalUser  = true;
    home  = "/home/teth-io";
    extraGroups  = [ "wheel" "networkmanager" "libvirtd" "gamemode" "openrazer" ];
    hashedPasswordFile = config.sops.secrets.password.path;
  };

  # XDG Desktop Portals
  xdg.portal = {
    enable = true;
    config = {
      common = {
        default = [
          "gnome"
          "gtk"
        ];
      };
      niri = {
        default = [
          "gnome"
          "gtk"
        ];
      };
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };
  #environment.pathsToLink = [ "/share/xdg-desktop-portal" "/share/applications" ];

  # security
  security = {
    polkit.enable = true;
    rtkit.enable = true;
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = false;
    };
  };
  systemd.user.services.niri-flake-polkit.enable = false;

  # increase max number of open file
  security.pam.loginLimits = [{
    domain = "*";
    type = "soft";
    item = "nofile";
    value = "65536";
  }{
    domain = "*";
    type = "hard";
    item = "nofile";
    value = "1048576";  
  }];

  # virt-manager
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };
  programs.virt-manager.enable = true;

  # flatpak si besoin
  services.flatpak.enable = true;

  # nautilus
  services.gvfs.enable = true;

  # keyring et agent ssh
  services.gnome.gcr-ssh-agent.enable = false;
  programs.ssh.startAgent = true;

  # sops-nix
  sops = {
    age.keyFile = "/root/.config/sops/age/keys.txt";
    secrets = {
      keepass = {
        format = "binary";
        sopsFile = ./secrets/keepass;
        mode = "400";
        owner = config.users.users.teth-io.name;
      };
      password = {
        neededForUsers = true;
        sopsFile = ./secrets/password.json;
      };
    };
  };

  # AppImage
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # desktop environnment
  programs.niri.enable = true;
  
  environment.systemPackages = with pkgs; [
    ## shell
    noctalia
    
    ## Apps
    yazi
    keepassxc
    mc
    qbittorrent
    seahorse
    owncloud-client
    (flameshot.override { enableWlrSupport = true; })
    nautilus
    file-roller
    wl-clipboard
    tor-browser
    xournalpp
    digikam
    loupe
    librewolf

    ## cli stack
    foot
    fish

    ## programming
    nil
    nixfmt
    texliveFull
    
    ## Utils
    zip
    unzip
    lazygit
    pavucontrol
    brightnessctl
    coreutils
    file
    findutils
    libnotify
    matugen
    usbutils
    ueberzugpp
    binutils
    pciutils
    dnsmasq
    fastfetch
    pciutils
    lshw
    fd
    busybox
    unrar
    dmidecode
    linuxPackages_latest.cpupower
  ];
}
