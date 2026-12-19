{
  description = "Modular NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";

    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    discordify.url = "github:itashki/discordify";
    discordify.inputs.nixpkgs.follows = "nixpkgs";
    relaksacher.url = "github:itashki/relaksacher";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      discordify,
      relaksacher,
      agenix,
      ...
    }:
    let
      localSettings = import ./hosts/nixos/settings.nix;
      llamaCppPrism = import ./packages/llama-cpp-prism.nix {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true;
          # Only compile CUDA kernels for this machine's GPU (RTX 5070, sm_120).
          config.cudaCapabilities = [ "12.0" ];
        };
      };
    in
    {
      packages.x86_64-linux.agenix = agenix.packages.x86_64-linux.default;
      packages.x86_64-linux.llama-cpp-prism = llamaCppPrism;

      nixosConfigurations = {
        ${localSettings.hostName} = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit localSettings agenix llamaCppPrism; };
          modules = [
            ./configuration.nix
            ./hosts/nixos/default.nix
            ./hardware-configuration.nix
            discordify.nixosModules.default
            relaksacher.nixosModules.default
            agenix.nixosModules.default
            home-manager.nixosModules.home-manager
            ./modules/home-manager.nix
          ];
        };
      };
    };
}
