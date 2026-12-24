{
  lib,

  stdenv,
  autoPatchelfHook,
  copyDesktopItems,
  fetchurl,
  imagemagick,
  makeDesktopItem,
  unzip,

  coreutils,
  gawk,
  gnugrep,
  iproute2,
  iptables,
  procps,
  systemd,
  util-linux,

  alsa-lib,
  fontconfig,
  libglvnd,
  libX11,
  libXext,
  libXi,
  libXrender,
  libXtst,
}:

let
  isX64 = !stdenv.hostPlatform.isAarch64;
  arch = if isX64 then "x64" else "arm64";

  desktopItem = makeDesktopItem {
    name = "incy";
    desktopName = "INCY";
    icon = "incy";
    exec = "incy";
    terminal = false;
    categories = [ "Network" ];
  };

  runtimePath = lib.makeBinPath [
    coreutils
    gawk
    gnugrep
    iproute2
    iptables
    procps
    systemd
    util-linux
  ];
in
stdenv.mkDerivation rec {
  pname = "incy";
  version = "3.9.12";

  src = fetchurl {
    url = "https://github.com/INCY-DEV/incy-platforms/releases/download/desktop-v${version}/incy-linux-${arch}-portable.zip";
    hash =
      if isX64 then
        "sha256-Dvo9FSEay/9q4RQsCId+FVdXDkaqa56thLMN2SASc2U="
      else
        "sha256-Jp8mE+o3tup+OjIFDEsSF2uW7EL5De2lfjDY2JTEoqI=";
  };

  dontUnpack = true;

  nativeBuildInputs = [
    stdenv.cc.cc
    autoPatchelfHook
    copyDesktopItems
    imagemagick
    unzip
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    libglvnd
    libX11
    libXext
    libXi
    libXrender
    libXtst
  ];

  desktopItems = [ desktopItem ];

  installPhase = ''
    runHook preInstall

    unzip "$src"
    mv "incy/" "portable/"
    mkdir -p "$out/bin/"
    cp -r "portable/" "$out/"

    # Install icons, resized with ImageMagick
    for size in 48 64 128 256; do
      install -D /dev/null "$out/share/icons/hicolor/''${size}x''${size}/apps/incy.png"
      magick portable/lib/incy.png \
        -filter Lanczos -resize "''${size}x''${size}" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/incy.png"
    done

    substitute ${./start.sh} "$out/bin/incy" \
      --replace-fail '$out' "$out"
    chmod 0555 "$out/bin/incy"

    # Patch incy-helper-linux.sh to use nix-aware paths
    helper="$out/portable/lib/app/resources/bin/incy-helper-linux.sh"
    workerDir="$out/portable/lib/app/resources/bin"
    substituteInPlace "$helper" \
      --replace-fail \
        'WORKER_DIR=/opt/incy/lib/app/resources/bin' \
        "WORKER_DIR=$workerDir" \
      --replace-fail \
        'WORKER_PATH=/usr/sbin:/usr/bin:/sbin:/bin' \
        'WORKER_PATH=${runtimePath}' \
      --replace-fail \
        'set -eu' \
        'set -eu; PATH=${runtimePath}; export PATH' \
      --replace-fail \
        '/bin/kill' \
        '${coreutils}/bin/kill' \
      --replace-fail \
        '[ ! -L "$1" ] || return 0' \
        'if [ "$1" = /nix/store ]; then
            [ "$info" = 0:1775 ]
            return
          fi
          [ ! -L "$1" ] || return 0'

    # Patch the policy to point at the helper
    install -D -m 0444 \
      "$out/portable/lib/app/resources/cc.incy.vpn.policy" \
      "$out/share/polkit-1/actions/cc.incy.vpn.policy"

    runHook postInstall
  '';

  meta = {
    description = "INCY desktop proxy client";
    homepage = "https://github.com/INCY-DEV/incy-platforms";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
