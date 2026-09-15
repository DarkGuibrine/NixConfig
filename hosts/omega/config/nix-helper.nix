{
  pkgs,
  ...
}:
{
  ## Nix / nh
  nix = {
    package = pkgs.lixPackageSets.latest.lix;
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ "root" "nixos" ];
    };
    gc.automatic = true;
  };
  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 8d --keep 7";
    flake = "/etc/nixos";
  };
}
