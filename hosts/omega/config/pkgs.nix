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
    zerotier
    just
    netbird
    openssl
    jq

    ## Git
    gitFull

    ## Editor
    vim

    ## Dev mínimo no servidor (toolchains completas vão no devShell)
    nixd
    dig
    opencode
  ];
}
