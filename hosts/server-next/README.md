Server headless (no gui, user ou meme de mdp pour root)
odroid H5 :
 - IBECC
 - PCIe ASPM (économie d'énergie)
 - Core™ i3 Processor N300
 - ram 16go 4800MHz CL40-40-40-77 1.10V  
FDE avec impermanence  
root on tmpfs  
RAID1 BTRFS chiffré sous nvme  
secure-boot et sops-nix  
maintenance automatisé  
et les goodies de la config de base

# boot process final

pour info dans l'ordre:
1 firmware --secure-boot-> load bootloader/kernel /boot
2 LUKS2 --tpm-> unlock root /nix
3 sops-nix --age-> déchiffre les secrets vers /run/secrets
4 crypttab --keyfile-> unlock les devices du RAID1 btrfs

# installation

disko n'est pas utilise pour le RAID1 car le keyfile n'est pas demander au boot par la suite (ne cree pas d'entre crypttab)
aussi l'entree fstab creer pour le BTFRS est par rapport a l'un des disques du raid plutot que l'UUID du fs ce qui aurait ete plus propre

prerequis :
- bien suivre le readme racine (e.g. luks & secure-boot)
- bien remettre le server en ip statique (en dhcp pour test sur vm)
- bien modifier les devices dans la config disk (nvme et plus vd)
- commenter la partie fstab et crypttab

une fois installe import AGE key et rebuild switch pour exposer le keyfile

connexion au tailnet  
fluxcd (voir k3s)

# root on RAM

root sur tmpfs : systeme sous impermanence, tout ce qui n'est pas declare sous nix ou whitelister se fait effacer au prochain demarrage

# BOOT

kernel latest (why not on utilise pas de ZFS ici)  
secure-boot

# network

Le server est boostrap en 1.1.1.1
le server doit être exempt de l'override dns de tailscale sinon lui même et les conteneurs n'auront plus de DNS en cas de redémarrage :
tailscale set --accept-dns=false

# maintenance automatique

maj system avec reboot automatique si besoin (maj kernel, init, ...)  
microcode  
Scrub et trim du fs  

# BTRFS Raid 1 sous LUKS

BTRFS choisie ici par simplicite : built-in dans le kernel, plus simple et permet d'utiliser le kernel latest a l'inverse du ZFS
le BTRFS n'a pas de chiffrement built-in donc on passe par LUKS

## encryption

exemple : creation d'un keyfile :
`dd bs=64 count=1 if=/dev/urandom of=/etc/cryptkey`
a ajouter dans le depots et exposer par SOPS-nix

chiffrement des 2 disques :

```
cryptsetup --key-size 512 luksFormat /dev/nvme0n1 /run/secrets/LUKS
cryptsetup --key-size 512 luksFormat /dev/nvme1n1 /run/secrets/LUKS
```

## autounlock

autounlock avec crypttab :

``` nix
  environment.etc.crypttab = {
    mode = "0600";
    text = ''
      # <volume-name> <encrypted-device> [key-file] [options]
      data1 UUID=6c02e713-c373-4b91-88e2-3338b57f648e /run/secrets/LUKS
      data2 UUID=78af289e-2292-49b7-86d4-37e7e7ec619c /run/secrets/LUKS
    '';
  };
```
blkid /dev/xxx pour l'UUID

manuelement :
`cryptsetup open --key-file=/run/secrets/LUKS --type luks /dev/** data1`

## RAID BTRFS

besoin que périphérique soit dévérouillé (voir ci-dessus)

`mkfs.btrfs -m raid1 -d raid1 /dev/mapper/data1 /dev/mapper/data2`

montage :  
Le RAID peut etre monte depuis son propre label ou UUID (ce qu'on utilise ici) ou avec ceux de n'importe quel disque qui le compose.

``` nix
  fileSystems."/mnt" = {
    device = "f39cfe27-d2f3-40dd-b752-2fba1c2f507c";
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
```

on reemploie les memes optimizations que le root disque

## snapshot

au reboot on cree le subvolume data pour pouvoir en prendre des snapshots et le subvolume .snapshots a l'interieur pour les accueilirs
`btrfs subvol create /mnt/data`
`btrfs subvol create /mnt/data/.snapshots`

snapshot (snapper)  
1 par heure jusqu'a 24  
1 par jours jusqu'a 7  
1 par semaine jusqu'à 4  
aucune sanpshot ensuite, on passe aux backup mensuelles (1 par mois retention de 12 mois)

``` nix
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
```

# impermanence

ici avec le module preservation  
inInitrd désigne les fichiers ou dossiers qui doivent être présent tôt dans le process de boot (donc ajouté à l'initrd)  
how = symlink désigne la méthode de montage a utiliser (mount ou du coup ici un lien symbolique). utile là ou le mount sera mal interpreté.
systemd.suppressedSystemUnits désigne le service a retirer de l'initrd, systemd-machine-id-commit plante avec /etc/marchine-id de preserver comme le but de ce service est de d'initialiser le machine id pour une machine qui ne le preserve pas. 

``` nix
  preservation = {
    enable = true;
    preserveAt."/nix/persistent" = {
      files = [
        { file = "/etc/machine-id"; inInitrd = true; }
        { file = "/root/.config/sops/age/keys.txt"; inInitrd = true; }
        { file = "/etc/ssh/ssh_host_rsa_key"; how = "symlink"; configureParent = true; }
        { file = "/etc/ssh/ssh_host_ed25519_key"; how = "symlink"; configureParent = true; }
        "/root/.local/share/fish/fish_history"
      ];
      directories = [
        "/etc/rancher"
        "/root/nix"
        "/var/lib/sbctl"
        "/var/lib/kubelet" 
        "/var/lib/rancher"
        "/mnt"
      ];
    };
  };
  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
```

# k3s

voir https://gitea.lan/admin/k3s

# disaster recovery

le RAID1 assure le fonctionnement du montage /mnt/data meme avec la perte d'un disque  
le montage en nofail des disques assure de ne pas faire echouer le boot process  
au demarrage il faut toutefois monter manuellememt le RAID `mount -o degraded /dev/mapper/(disque survivant) /mnt/data`
