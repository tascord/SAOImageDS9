{
  description = "SAOImage DS9 - astronomical imaging and data visualization application";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      ds9Package = pkgs:
        let
          inherit (pkgs) lib stdenv;
        in
        stdenv.mkDerivation {
          pname = "ds9";
          version = "8.7";

          src = ./.;

          nativeBuildInputs = with pkgs; [
            autoconf
            automake
            perl          # required by OpenSSL's ./config
            which         # used by unix/configure to locate xml2-config and xslt-config
            zip
            tcl           # provides tclsh for build scripts
          ];

          buildInputs = with pkgs; [
            libxml2       # provides xml2-config
            libxslt       # provides xslt-config
            zlib
            xorg.libX11
            xorg.libXt
            xorg.libXft
            xorg.libXext
            xorg.libSM
            xorg.libICE
            xorg.xorgproto
          ];

          configurePhase = ''
            runHook preConfigure
            ./unix/configure
            runHook postConfigure
          '';

          buildPhase = ''
            runHook preBuild
            make
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p $out/bin
            cp bin/ds9 $out/bin/
            # install xpa tools if present
            for f in bin/xpa*; do
              [ -f "$f" ] && cp "$f" $out/bin/
            done
            runHook postInstall
          '';

          meta = with lib; {
            description = "Astronomical imaging and data visualization application";
            longDescription = ''
              SAOImage DS9 is an astronomical imaging and data visualization application.
              DS9 supports FITS images and binary tables, multiple frame buffers, region
              manipulation, and numerous scale algorithms and colormaps.
            '';
            homepage = "https://sites.google.com/cfa.harvard.edu/saoimageds9";
            license = licenses.lgpl21Plus;
            platforms = [ "x86_64-linux" "aarch64-linux" ];
            mainProgram = "ds9";
          };
        };

      devShell = pkgs:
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
            echo "The ds9 binary will be placed in: \$(pwd)/bin/ds9"
          '';
        };
    in
    {
      packages = forAllSystems (system: {
        default = ds9Package nixpkgs.legacyPackages.${system};
        ds9    = ds9Package nixpkgs.legacyPackages.${system};
      });

      devShells = forAllSystems (system: {
        default = devShell nixpkgs.legacyPackages.${system};
      });
    };
}
