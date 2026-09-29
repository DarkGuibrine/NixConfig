# Transmission nativo (par do Seanime; substitui o container linuxserver).
#
# A senha do RPC não cabe em option de arquivo: o módulo só aceita string.
# `settings."rpc-password"` recebe o hash que o próprio Transmission gera
# (Settings > RPC > Generate a New Password). Não é a senha em texto plano,
# mas ainda assim fica no Nix store.
#
# A RPC fica presa ao loopback (o compose expunha 9091 na wt0); para chegar
# nela use `ssh -L 9091:127.0.0.1:9091 omega`. A porta peer continua pública.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
  cfg = config.selfHost;
  data = n: "${cfg.dataDir}/${n}";
in
{
  config.hosts.omega.nixos = mkIf (cfg.enable.seanime && cfg.enable.transmission) {
    services.transmission = {
      enable = true;
      home = data "transmission";

      openPeerPorts = true;
      # RPC presa ao loopback: ver nota no topo do arquivo.
      openRPCPort = false;
      performanceNetParameters = true;

      settings = {
        download-dir = "${data "transmission"}/complete";
        incomplete-dir-enabled = true;
        incomplete-dir = "${data "transmission"}/incomplete";

        peer-port = 51413;
        rpc-port = 9091;
        # Só a malha NetBird (wt0) fala com a RPC.
        rpc-bind-address = "127.0.0.1";

        "rpc-authentication" = true;
        "rpc-password" = "SUBSTITUA_PELO_HASH_RPC";
        "rpc-whitelist-enabled" = true;
        "rpc-whitelist" = "127.0.0.1";

        message-level = 1;
        umask = 18;
      };
    };

    systemd.tmpfiles.rules = [
      "d ${data "transmission"} 0755 root root - -"
      "d ${data "transmission"}/complete 0755 transmission transmission - -"
      "d ${data "transmission"}/incomplete 0755 transmission transmission - -"
    ];
  };
}
