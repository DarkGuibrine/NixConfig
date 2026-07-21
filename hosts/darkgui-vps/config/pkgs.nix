{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    ## CLI
    curl
    wget
    screen
    fish
    btop
    fastfetch
    unzip
    unrar
    zerotierone
    ookla-speedtest
    just
    cargo
    gcc
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.netbird
    openssl
    jq

    ## Git
    gitFull
    git

    ## Editor
    vim

    ## Dev
    nixd
    python3

    ## Segurança
    dig
  ];
}
