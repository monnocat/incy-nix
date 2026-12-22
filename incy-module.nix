{
  config,
  lib,
  pkgs,
  ...
}:

let
  incy = (pkgs.callPackage ./incy.nix { });
in
{
  environment.systemPackages = with pkgs; [
    incy
  ];

  security.polkit.enable = true;

  # Install the helper script. Can't be part of the package itself.
  system.activationScripts.incyHelper.text = ''
    ${pkgs.coreutils}/bin/install -D -m 0555 \
      ${incy}/portable/lib/app/resources/bin/incy-helper-linux.sh \
      /usr/lib/incy/incy-helper-linux.sh
  '';
}
