{
  stdenv,
  lib,
  fetchurl,
  autoPatchelfHook,
  unzip,

  libglvnd,
  libX11,
  fontconfig,
  libXext,
  alsa-lib,
  libXrender,
  libXtst,
  libXi,
}:

let
  isAarch64 = stdenv.hostPlatform.isAarch64;
  arch = if isAarch64 then "arm64" else "x64";
in
stdenv.mkDerivation rec {
  pname = "incy";
  version = "3.9.1";

  src = fetchurl {
    url = "https://github.com/INCY-DEV/incy-platforms/releases/download/desktop-v${version}/incy-linux-${arch}-portable.zip";
    hash =
      if isAarch64 then
        "sha256-3+A9VYNilvIyNazuny3CRqDAJrysVz8g7OBRaDVKfSA="
      else
        "sha256-7E7ePptYSjhqD2LlncCGxQrjGsJmxgcEPNBVf/YC2Zc=";
  };

  dontUnpack = true;

  nativeBuildInputs = [
    stdenv.cc.cc
    autoPatchelfHook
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

  installPhase = ''
    runHook preInstall

    unzip "$src"
    mv "incy/" "run/"
    mkdir -p "$out/bin/" "$out/run/"
    cp -r "run/" "$out/"

    substitute ${./start.sh} "$out/bin/incy" \
      --replace-fail '$out' "$out"

    chmod +x "$out/bin/incy"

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
