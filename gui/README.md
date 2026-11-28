# gui.nix

La configuration communes a toutes mes installations avec interfaces graphique

## overlays

permet d'override le parametrage des packages pour fix divers problèmes

## utilisateurs

ici `mutableUsers = false;` pour les rendre declaratif, autrement dit les utilisateurs ne seront pas gerables autrement que par les fichiers de configurations.
le mdp correspond au secret dans password.json gérer par sops-nix
`hashedPasswordFile = config.sops.secrets.password.path;`
il se déclare aussi d'une façon specifique sous sops-nix :

``` nix
      password = {
        neededForUsers = true;
        sopsFile = ./secrets/password.json;
      };
```

## securité

on utilise sudo-rs pour sudo et su  
on augmente aussi le nombre maximal de fichier pouvant etre ouvert, utile dans certaine situation notamment la compilation  
rtkit est la pour du real-time scheduling de certain process et donc ameliorer les perf  

## BTRFS

a l'inverse du server qui lui est en LTS pour la compatibilite ZFS on utilise ici le kernel latest (voir kernel.nix) pour la performance et le BTFS pour beneficier du COW, checksumming et autres attributs d'un fs moderne.
Activation du trim et scrub

trimming car définir un discard au niveau des options de montage a un impact sur les performances, planifier un block discard périodique est généralement mieux

## GUI

| type |  choix  | infos |
|----------|----------|----------|
| desktop protocol | wayland | moderne |
| display manager | ly | TUI, pixel animation |
| environnement | niri | hyper agreable |
| DE shell |  noctalia  | basé sur quickshell (best), le plus aboutie |
| terminal |  foot  | moderne, minimaliste, légé, rapide et complet  [ranking](https://ucs-detect.readthedocs.io/results.html#general-tabulated-summary) |
| shell |  fish  | meilleur navigation, completion et gestion d'erreur/hang |
| graphics |  vulkan  | moderne |
| sounds |  pipewire  | moderne |
| launcher |  noctalia  | built-in |
| icons | Papirus-Dark | classique |
| cursor | Bibata original ice | classique |
| editor | doom emacs | sane defaults, extensible, customizable, org mode |
| web browser | librewolf | sane defaults |

## autre

bluetooth  
keyring pour les apps qui l'utilise  
ssh-agent pour les gestion des clefs ssh par keepass   
police Inter pour les apps et blex mono nerd font pour le terminal  
nautilus pour la gestion des fichiers par xdg-portal  
sops pour la mise a disposition de secrets  

## Home-manager & home.nix

permet d'etendre la capacite de Nixos aux environnements utilisateur en les rendants declaratif.  
Integre la configuration de plusieurs app (module foot, noctalia) et du theming (curseur, icon, theme...)

# disk-config.nix

la configuration de disque utilisé par disko  
root on BTRFS sous LUKS

nvme0n1  
- nvme0n1p1 VFAT 512M /boot  
- nvme0n1p2 LUKS 100%  
-- crypted btrfs -f subvol /  

divers optimisation dans le parametrage du system de fichier :  

```
                        mountOptions = [ 
                          "rw"
                          "noatime"
                          "ssd"
                          "space_cache=v2"
                          "compress-force=zstd:1" 
                        ];
```

Ici le disque est compressé en ZSTD compression level 1 avec divers optimizations pour ssd  
Pas de discard au niveau du montage car cela degrade les perf. un trimming perdiodique est plus adapte.

# kernel

override du kernel latest avec config cachyos compile avec optimization d'achitecure et fulllto  
https://wiki.gentoo.org/wiki/Kernel/Optimization

compilation :  
- en LLVM/clang  
- en march=native avec la config associe (kernel 6.16+)  
- avec fulltlo et la config associe (kernel 5.12+)  
- en -O3
- avec le Control-Flow Integrity de clang

optimization :
- bore scheduler bore
- full preemption
- bbr3
- huge page

note : les options de configuration du kernel en fonctionnement sont disponibles sous /proc/config.gz  
exemple :  
```
cat /proc/config.gz | gunzip > running.config
cat running.config | grep LTO  
cat running.config | grep NATIVE  
```

# ACKNOWLEDGEMENTS :  

[linuxmobile](https://github.com/linuxmobile/kaku)
