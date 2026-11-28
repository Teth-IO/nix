# Gaming machine

CPU: AMD Ryzen 7 9800X3D (3D cache de 104MB) : Tout les coeurs ont accès au 3D cache, pas d'asymétrie ou de latence suppélemtnaire avec dual CCD  
GPU: Sapphire pure AMD Radeon RX 9060 XT (PCIe 5.0 x16, 16 GB GDDR6 126 bit) : Constructeur de qualité  
ram: Patriot Viper Venom DDR5 (DDR5 32Go 6400MT/s CL32)  
mobo: MSI MAG B850MMORTAR WIFI : A tout ce qui est nécessaire (BIOS flashback (maj bios sans cpu et ram), heatsink pour composant, diode de debugage) + wireless qualcomm et EZ config par le bios  
nvme: SanDisk WD_BLACK SN8100 2To (TLC, gen 5, 2to)

+ alimentation gold, water cooling et boitier fractal design north

## conf hardware

driver 32bit pour steam  
overdrive d'amdgpu pour overclocking par LACT  
rocmPackages.clr.icd pour le support d'openCL (gpu computing)  

## app

openrazer pour un meilleur driver et donc une meilleur précision de la souris  
lutris comme app pour gestion des jeux non steam  
steam override pour gamemode et ntsync par défaut  
protonplus pour maj des runner  
override de btop pour inclure la gestion du gpu  
gamemode d'installé et paramètré a toute fin utile  

# gaming optimization

- ajout du module ntsync (davantage de perf avec wine)
- CPU frequency scaling : amd-pstate-epp par defaut
- gamemode : permet differentes optimisations :
  - general : augmente la priorite du process avec nice et ioprio
  - gpu : overclock le gpu a l'aide du DPM (dynamic power management) ;; pas active, mais utile si gpu en fin de vie
  - cpu : Permet de park et pin les coeur du cpu (utile pour limiter le multithreading aux coeur avec V-Cache et/ou avec un profil EPP desirer) et de parametrer l'utilisation du 3D V-Cache d'AMD 3D V-Cache (utile que pour les dual CCD). pas utile pour notre 9800X3D car tout les coeur ont access au V-Cache (peut aussi être géré au niveau du BIOS e.g. x3d gaming mode de MSI)
- amdgpu.overdrive.enable active le PowerPlay feature mask (ppfeaturemask avec 0xfffd7fff) pour l'overcloaking

Niveau hardware la carte mère gère l'overcloaking de la RAM

cote reseau revoir les sysctl de configuration.nix

rappel de l'opti kernel :
kernel compile en native + fulllto  
responsiveness systeme ameliore avec le scheduler bore & full preemption

wayland native gaming :
`PROTON_ENABLE_WAYLAND=1 %command%` a ajouter au lancement du jeux  
permet de lancer le jeux nativement sous wayland sans passer par la traduction xwayland
