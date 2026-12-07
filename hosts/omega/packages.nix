{
  flake.modules.nixos.omega =
    { pkgs, ... }:
    {
      # Utilitários base (btop, fastfetch, ripgrep, fd, jq, ncdu, dig, unzip, unrar)
      # já vêm de `modules/system/base.nix`.
      environment.systemPackages = with pkgs; [
        just
        nixd
        opencode
        openssl
        rclone
        tea
        zellij
      ];
    };
}
