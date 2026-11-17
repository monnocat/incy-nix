#!/bin/sh

#! Copied from https://github.com/f1v3nt5/incy-nix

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
exec "$out/run/bin/incy" "\$@" # $out here is substituted for the real value
