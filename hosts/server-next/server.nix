{
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/minimal.nix")
    ./disks/disk-luks-btrfs-impermanence.nix
    ../../base/configuration.nix
  ];
  
  # boot
  boot = {
    #supportedFilesystems = ["bcachefs"];
    kernelPackages = pkgs.linuxPackages_latest;
  };
  
  # réseau
  networking = {
    hostName = "server-next";
    extraHosts = "192.168.1.201 gitea.lan";
    firewall.allowedTCPPorts = [ 6443 ];
    nameservers = [ "1.1.1.1" ];
    interfaces = {
      eth0 = {
        ipv4.addresses = [{
          address = "192.168.1.201";
          prefixLength = 24;
        }];
      };
    };
    defaultGateway = {
      address = "192.168.1.1";
      interface = "eth0";
    };
  };
  
  # Maj auto
  system.autoUpgrade = {
    enable = true;
    flake = "git+https://gitea.lan/admin/nix";
    dates = "07:00";
    allowReboot = true;
  };

  # microcode
  hardware.cpu.intel.updateMicrocode = true;

  # fs
  ## Scrub
  #services.bcachefs.autoScrub.enable = true;
  services.btrfs.autoScrub.enable = true;
  ## trimming
  services.fstrim.enable = true;
  
  # thermal daemon (intel only)
  services.thermald.enable = true;

  # k3s
  services.k3s.enable = true;

  # env var 
  environment.variables.KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";

  # preservation
  preservation = {
    enable = true;
    preserveAt."/nix/persistent" = {
      files = [
        { file = "/etc/machine-id"; inInitrd = true; }
        { file = "/root/.config/sops/age/keys.txt"; inInitrd = true; }
        { file = "/etc/ssh/ssh_host_rsa_key"; how = "symlink"; configureParent = true; }
        { file = "/etc/ssh/ssh_host_ed25519_key"; how = "symlink"; configureParent = true; }
        "/root/.local/share/fish/fish_history"
        "/etc/ssl/certs/lan.pem"
      ];
      directories = [
        "/etc/rancher"
        "/root/nix"
        "/var/lib/sbctl"
        "/var/lib/kubelet" 
        "/var/lib/rancher"
        "/var/lib/tailscale"
        "/var/lib/docker/containerd/daemon"
      ];
    };
  };
  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

  # packages
  environment.systemPackages = with pkgs; [
    restic
    fluxcd
    rsync
  ];

  # docker
  virtualisation.docker.enable = true;

  # sops-nix
  sops = {
    age.keyFile = "/root/.config/sops/age/keys.txt";
    defaultSopsFile = ./secrets/restic.json;
    defaultSopsFormat = "json";
    secrets = {
      AWS_DEFAULT_REGION = {};
      RESTIC_REPOSITORY = {};
      AWS_ACCESS_KEY_ID = {};
      AWS_SECRET_ACCESS_KEY = {};
      RESTIC_PASSWORD = {};
      LUKS = {
        format = "binary";
        sopsFile = ./secrets/luks;
        mode = "400";
      };
    };
  };

 # autounlock des disques
 environment.etc.crypttab = {
   mode = "0600";
   text = ''
     # <volume-name> <encrypted-device> [key-file] [options]
     data1 UUID=d2465da3-9a93-4ee0-8425-336f09857be8 /run/secrets/LUKS
     data2 UUID=e607711c-ac5d-4b48-bdf0-70c3761586fe /run/secrets/LUKS
   '';
 };

 # montage du raid
 fileSystems."/mnt" = {
   device = "UUID=809f23e5-f181-4c78-a45b-2d1f66550dea";
   fsType = "btrfs";
   options = [
     "rw"
     "noatime"
     "nofail" # important pour eviter de planter tout le system en cas de pb de boot sur le RAID
     "ssd"
     "space_cache=v2"
     "compress-force=zstd:1"
   ];
 };

  # snapshot
  services.snapper = {
    snapshotInterval = "hourly";
    cleanupInterval = "1d";
    configs = {
      data = {
        SUBVOLUME = "/mnt/data";
        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;
        TIMELINE_LIMIT_HOURLY = "24";
        TIMELINE_LIMIT_DAILY = "7";
        TIMELINE_LIMIT_WEEKLY = "4";
        TIMELINE_LIMIT_MONTHLY = "0";
        TIMELINE_LIMIT_YEARLY = "0";
        BACKGROUND_COMPARISON = "yes";
        NUMBER_CLEANUP = "no";
        NUMBER_MIN_AGE = "1800";
        NUMBER_LIMIT = "50";
        NUMBER_LIMIT_IMPORTANT = "10";
        EMPTY_PRE_POST_CLEANUP = "yes";
        EMPTY_PRE_POST_MIN_AGE = "1800";
      };
    };
  };
  
  system.stateVersion = "26.11";
}
