# Legacy nix-shell entry point.
# For flake-based workflows, use: nix develop
{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  packages = with pkgs; [
    autoconf
    automake
    perl
    which
    zip
    tcl
    libxml2
    libxslt
    zlib
    xorg.libX11
    xorg.libXt
    xorg.libXft
    xorg.libXext
    xorg.libSM
    xorg.libICE
    xorg.xorgproto
    pkg-config
  ];

  shellHook = ''
    echo "SAOImageDS9 development environment"
    echo ""
    echo "To build DS9:"
    echo "  ./unix/configure"
    echo "  make"
    echo ""
    echo "The ds9 binary will be placed in: $(pwd)/bin/ds9"
  '';
}
