# incy-nixos

A Nix-aware wrapper for [INCY](https://github.com/INCY-DEV/incy-platforms)

## Usage

- With flakes:

    ```nix
    {
      inputs.incy-nix.url = "github:monnocat/incy-nix";

      outputs = { nixpkgs, incy-nix, ... }: {
        nixosConfigurations.<SYSTEM_NAME> = nixpkgs.lib.nixosSystem {
          modules = [
            incy-nix.nixosModules.default
          ];
        };
      };
    }
    ```

- Without flakes:
    ```nix
    {
      environment.systemPackages = with pkgs; [
        (pkgs.callPackage ./incy.nix { })
      ];
    }
    ```

This package supports both `x86_64-linux` and `aarch64`.

Note: This package comes bundled with some setup, namely enabling polkit and installing a helper script. It is contained in the [nixos module](incy-module.nix), so if you don't want that, only add the package and make your own setup.
