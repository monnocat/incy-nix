{
  outputs = { self, nixpkgs, ... }: {
    packages.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.callPackage ./incy.nix { };

    packages.aarch64-linux.default = nixpkgs.legacyPackages.aarch64-linux.callPackage ./incy.nix { };

    nixosModules.default = import ./incy-module.nix;
  };
}
