{
  pkgs ? let
    lock = (builtins.fromJSON (builtins.readFile ./flake.lock)).nodes.nixpkgs.locked;
    nixpkgs = fetchTarball {
      url = "https://github.com/nixos/nixpkgs/archive/${lock.rev}.tar.gz";
      sha256 = lock.narHash;
    };
  in
    import nixpkgs {overlays = [];},
  hpkgs,
  pre-commit-check,
  ...
}: let
  site = hpkgs.callCabal2nix "xfeusw-website" ./. {};
in
  pkgs.stdenv.mkDerivation {
    name = "xfeusw-website";

    # Build time dependencies
    nativeBuildInputs = with pkgs; [
      git
      nixd
      statix
      deadnix
      alejandra
    ];

    # Runtime dependencies
    buildInputs = [
      hpkgs.cabal-install
      hpkgs.cabal-add
      hpkgs.haskell-language-server
      hpkgs.fourmolu
      hpkgs.hlint
      hpkgs.hpack
      hpkgs.cabal-fmt
      hpkgs.hakyll
      hpkgs.clay

      pkgs.just
      pkgs.alejandra
      pkgs.zlib
      pkgs.treefmt
      pkgs.libpq.dev
      pkgs.zlib.dev
      pkgs.libz
      pkgs.pkg-config
      pkgs.xz

      site
      pre-commit-check.enabledPackages
    ];

    # Things to run before entering devShell
    shellHook = ''
      ${pre-commit-check.shellHook}
    '';

    # Environmental variables
    NIX_CONFIG = "extra-experimental-features = nix-command flakes";
  }
