{
  hosts.omega.nixos =
    { pkgs, ... }:
    {
      # Utilitários base (btop, fastfetch, ripgrep, fd, jq, ncdu, dig, unzip, unrar)
      # já vêm de `modules/nixos/common/base.nix`.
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
