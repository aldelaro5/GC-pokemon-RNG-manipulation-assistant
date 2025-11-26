let
  pkgs = import <nixpkgs> {};
in
pkgs.callPackage ./gc-rng.nix { }
