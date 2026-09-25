{ ... }:
{
  hosts.omega.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        screen
        btop
        fastfetch
        unzip
        unrar
        just
        openssl
        jq

        nixd
        dig
        opencode
      ];
    };
}
