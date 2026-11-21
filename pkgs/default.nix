pkgs: {
  game-performance = pkgs.callPackage ./game-performance.nix { };
  graphify-nix = pkgs.callPackage ./graphify-nix.nix { };
  kerver = pkgs.callPackage ./kerver.nix { };
  topmem = pkgs.callPackage ./topmem.nix { };
  zink-run = pkgs.callPackage ./zink-run.nix { };
}
