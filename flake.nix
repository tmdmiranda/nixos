{
  description = "NixOS Tigas Conf";

  inputs = {
      nixpkgs.url = "github:Nixos/nixpkgs/nixos-unstable";

          home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      };

      codex-cli-nix.url = "github:sadjow/codex-cli-nix";
      radare2.url = "github:radareorg/radare2";
      pwndbg.url = "github:pwndbg/pwndbg/dev";
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
  let

    mkNixosSystem = { system, hostname, username, extraModules ? [] }:
      nixpkgs.lib.nixosSystem{
        inherit system;


        specialArgs = {inherit inputs; };

        modules = [
        ./hosts/${hostname}/configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = {
                inherit inputs;
                hostname = hostname;
              };

              users.${username} = import ./hosts/${hostname}/home.nix;
            };
          } 
        ] ++extraModules;
      };
    in {
      templates.c = {
        path = ./templates/c;
        description = "C17 with GCC and clangd";
        welcomeText = "Run direnv allow, or nix develop, then launch your editor from that shell. The shell generates .clangd.";
      };

      templates.cpp = {
        path = ./templates/cpp;
        description = "C++17 with GCC and clangd";
        welcomeText = "Run direnv allow, or nix develop, then launch your editor from that shell. The shell generates .clangd.";
      };

      templates.cuda = {
        path = ./templates/cuda;
        description = "CUDA 12.8 with nvcc and clangd for the RTX 4050";
        welcomeText = "Run direnv allow, or nix develop, then launch your editor from that shell. The shell generates .clangd.";
      };

      templates.zig = {
        path = ./templates/zig;
        description = "Zig project shell (zig + zls, matched versions)";
      };

      nixosConfigurations = {
        laptop = mkNixosSystem {
          system = "x86_64-linux";
          hostname = "laptop";
          username = "tiago"; 
        };
      };
  };
}
