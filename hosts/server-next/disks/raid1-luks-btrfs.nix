{
  disko.devices = {
	  disk = {
      data1 = {
        type = "disk";
        device = "/dev/vdb";
        content = {
          type = "luks";
          name = "data1"; #nom sous /dev/mapper/
          settings = {
            keyFile = "/run/secrets/LUKS";
          };
        };
      };
      data2 = {
        type = "disk";
        device = "/dev/vdc";
        content = {
          type = "luks";
          name = "data2"; #nom sous /dev/mapper/
          settings = {
            keyFile = "/run/secrets/LUKS";
          };
          content = {
            type = "btrfs";
            extraArgs = [
              "-m raid1"
              "-d raid1"
              "/dev/mapper/data1"
            ];
            subvolumes = {
              "data" = {
                mountpoint = "/mnt/data";
                mountOptions = [
                  "rw"
                  "noatime"
                  "nofail" # important pour eviter de planter tout le system en cas de pb de boot sur le RAID
                  "ssd"
                  "space_cache=v2"
                  "compress-force=zstd:1"
                ];
              };
            };
          };
        };
      };
    };
  };
}
