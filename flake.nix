{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";
    sops-nix.url = "github:Mic92/sops-nix";
    preservation.url = "github:nix-community/preservation";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs = {
        doomdir.url = "./gui/modules/doom.d";
        nixpkgs.follows = "nixpkgs";
      };
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
  };

  outputs = inputs: 
  {
    nixosConfigurations.server = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        ./hosts/server/server.nix
        inputs.disko.nixosModules.disko
        inputs.nixos-facter-modules.nixosModules.facter
        { config.facter.reportPath = ./hosts/server/facter.json; }
        inputs.sops-nix.nixosModules.sops
      ];
    }; 
    nixosConfigurations.server-next = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        ./hosts/server-next/server.nix
        inputs.disko.nixosModules.disko
        inputs.preservation.nixosModules.default
        inputs.nixos-facter-modules.nixosModules.facter
        { config.facter.reportPath = ./hosts/server-next/facter.json; }
        inputs.sops-nix.nixosModules.sops
      ];
    };
    nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        ./hosts/laptop/laptop.nix
        inputs.disko.nixosModules.disko
        inputs.nixos-facter-modules.nixosModules.facter
        { config.facter.reportPath = ./hosts/laptop/facter.json; }
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            extraSpecialArgs = {
              inherit inputs;
            };
            useGlobalPkgs = true;
            useUserPackages = true;
          };
        }
        inputs.sops-nix.nixosModules.sops
        ({ pkgs, ... }:
          {
            nixpkgs.overlays = [
              inputs.nix-cachyos-kernel.overlays.default
            ];
          }
        )
      ];
    };
    nixosConfigurations.workstation = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        ./hosts/workstation/workstation.nix
        inputs.disko.nixosModules.disko
        inputs.nixos-facter-modules.nixosModules.facter
        { config.facter.reportPath = ./hosts/workstation/facter.json; }
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            extraSpecialArgs = {
              inherit inputs;
            };
            useGlobalPkgs = true;
            useUserPackages = true;
          };
        }
        inputs.sops-nix.nixosModules.sops
        ({ pkgs, ... }:
          {
            nixpkgs.overlays = [
              inputs.nix-cachyos-kernel.overlays.default
            ];
          }
        )
      ];
    };
  };
}
