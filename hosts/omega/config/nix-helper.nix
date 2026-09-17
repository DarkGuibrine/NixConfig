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

  # Necessário p/ rodar binários dinâmicos genéricos (ex.: opencode
  # baixado pelo Zed em ~/.local/share/zed/external_agents).
  # Sem isso dá: "exit status: 127 / Could not start dynamically
  # linked executable" (https://nix.dev/permalink/stub-ld).
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ ];
  };
}
