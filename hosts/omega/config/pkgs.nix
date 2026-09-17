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
    unrar # unfree: necessário p/ descompactar rar
    # zerotier removido: overlay padrão é NetBird (100.104.0.0/16)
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
