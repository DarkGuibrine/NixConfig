# Jogos: Steam, gamemode, gamescope e MangoHud. Sem daemons de prioridade
# (ADR-011: o escalonamento fica com o `scx_lavd`).
_: {
  bundles.gaming = {
    nixos = [ "gaming" ];
    home = [ "gaming" ];
  };
}
