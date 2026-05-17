{
  description = "ptouch-print Brother label printer driver in NixOS";

  # Nixpkgs / NixOS version to use.
  inputs.nixpkgs.url = "nixpkgs/nixos-25.11";

  outputs = {
    self,
    nixpkgs,
  }: let
    # to work with older version of flakes
    lastModifiedDate = self.lastModifiedDate or self.lastModified or "19700101";

    # Generate a user-friendly version number.
    version = "v1.8";

    # System types to support.
    supportedSystems = ["x86_64-linux" "aarch64-linux"];

    # Helper function to generate an attrset '{ x86_64-linux = f "x86_64-linux"; ... }'.
    forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

    # Nixpkgs instantiated for supported system types.
    nixpkgsFor = forAllSystems (system:
      import nixpkgs {
        inherit system;
        overlays = [self.overlays.default];
      });
  in {
    # A Nixpkgs overlay.
    overlays.default = final: prev: {
      ptouch-print = let
        builddir = "$out/build";
        installdir = "$out/install";
      in
        with final;
          stdenv.mkDerivation rec {
            pname = "ptouch-print";
            inherit version;

            src = builtins.fetchGit {
              url = "https://git.familie-radermacher.ch/linux/ptouch-print.git/";
              rev = "76c419f952a65384e759646d313c52a7b398e697"; # v1.8
            };

            nativeBuildInputs = [cmake gcc gnumake pkg-config];

            buildInputs = [gettext gd git argp-standalone libusb1];

            configurePhase = ''
              mkdir -p "${builddir}"
              export DESTDIR="${installdir}"
              cmake -B"${builddir}" -S.
            '';

            buildPhase = ''
              cmake --build ${builddir} --target=install
            '';

            installPhase = ''
              rm -rf "${builddir}"
              mv ${installdir}/usr/* "$out"
              rmdir "${installdir}/usr"
              rmdir "${installdir}"
              mkdir "$out/etc"
              cp -r udev "$out/etc/udev"
            '';
          };
    };

    # Provide some binary packages for selected system types.
    packages = forAllSystems (system: rec {
      inherit (nixpkgsFor.${system}) ptouch-print;
      # The default package for 'nix build'. This makes sense if the
      # flake provides only one package or there is a clear "main"
      # package.
      default = ptouch-print;
    });
  };
}
