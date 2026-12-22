#!/usr/bin/env nix-shell
#! nix-shell -i bash --pure
#! nix-shell -p bash

set -euo pipefail

#! A script that automatically fetches new hashes for a new version of the app.

version=$(nix eval --raw '.#packages.x86_64-linux.incy.version')

# $1 version
# $2 arch
url() {
    echo "https://github.com/INCY-DEV/incy-platforms/releases/download/desktop-v$1/incy-linux-$2-portable.zip"
}

# $1 version
# $2 arch
hash() {
    nix hash convert --hash-algo sha256 --from nix32 "$(nix-prefetch-url "$(url "$1" "$2")")"
}

x64=$(hash "$version" 'x64')
arm64=$(hash "$version" 'arm64')

echo "hash = if isX64 \
then \"$x64\" \
else \"$arm64\";"
