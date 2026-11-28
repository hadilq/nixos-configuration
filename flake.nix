{
  description = "NixOS baremetal configuration";

  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixarchy = {
      url = "github:olafkfreund/nixarchy/release";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secret-broker = {
      url = "github:hadilq/secret-broker/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      determinate,
      nixpkgs,
      nixarchy,
      secret-broker,
      ...
    }@attrs:
    {
      nixosConfigurations.darter = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = attrs;
        modules = [
          determinate.nixosModules.default
          nixarchy.nixosModules.nixarchy
          secret-broker.nixosModules.default
          ./darter/configuration.nix
        ];
      };

      nixosConfigurations.mini = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = attrs;
        modules = [
          ./mini/configuration.nix
        ];
      };

      nixosConfigurations.macy = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = attrs;
        modules = [
          nixarchy.nixosModules.nixarchy
          secret-broker.nixosModules.default
          ./macy/configuration.nix
        ];
      };

      formatter."x86_64-linux" = nixpkgs.legacyPackages."x86_64-linux".nixfmt-tree;
    };
}
