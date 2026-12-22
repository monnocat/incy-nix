{
  outputs = { self, nixpkgs, ... }: {
    packages.x86_64-linux = rec {
      incy = nixpkgs.legacyPackages.x86_64-linux.callPackage ./incy.nix { };
      default = incy;
    };

    packages.aarch64-linux = rec {
      incy = nixpkgs.legacyPackages.aarch64-linux.callPackage ./incy.nix { };
      default = incy;
    };

    nixosModules.default = import ./incy-module.nix;
  };
}
