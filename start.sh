#!/bin/sh

#! A wrapper script that applies some fixes.

# Check that the helper exists and is executable.
helper=/usr/lib/incy/incy-helper-linux.sh
if [ ! -x "$helper" ]; then
    printf '%s\n' "[WARN] INCY: Linux helper is missing or not executable: $helper" >&2
fi

# Create a local link to the global desktop entry to prevent INCY from modifying it.
mkdir -p "$HOME/.local/share/applications"
ln -sfnT -- \
    /run/current-system/sw/share/applications/incy.desktop \
    "$HOME/.local/share/applications/incy.desktop"

#* Copied from https://github.com/f1v3nt5/incy-nix
# incy is a Kotlin/Compose Desktop app rendered through Skiko. On Wayland
# compositors (niri, Hyprland, sway) it runs via XWayland, where the default
# OpenGL redrawer mis-sizes its framebuffer when the WM resizes the window:
# the UI ends up drawn in the top-left corner and the rest of the window is
# black. Two things are needed to make it behave:
#   * _JAVA_AWT_WM_NONREPARENTING=1 — AWT must know the WM does not reparent
#     windows (true for Wayland/tiling compositors), otherwise it never
#     tracks resize events and the surface stays at its initial size.
#   * SKIKO_RENDER_API=SOFTWARE — force Skiko's CPU renderer instead of the
#     broken GLX/OpenGL path under XWayland.
#
# incy rewrites its own desktop entry at launch to point at the running
# binary (via /proc/self/exe), so the shipped + system desktop entries point
# at this wrapper PATH ($out/bin/incy). Launchers (vicinae) resolve the
# desktop entry and run the wrapper, which carries the env into the JVM.
export _JAVA_AWT_WM_NONREPARENTING=1
export SKIKO_RENDER_API=SOFTWARE

#* $out here is substituted for the real value
# shellcheck disable=SC2154
exec "$out/portable/bin/incy" "\$@"
