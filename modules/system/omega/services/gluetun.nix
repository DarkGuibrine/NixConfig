# Gluetun (ProtonVPN WireGuard) + cliente NetBird como exit node.
#
# Aqui o Nix gerencia containers em vez de serviços nativos de propósito: o
# cliente NetBird precisa viver DENTRO do namespace de rede do gluetun para
# que o tráfego dos peers saia pela VPN. O `services.netbird.clients` do
# nixpkgs criaria a wt0 no host, o que mudaria a topologia da malha.
#
# O `nfthack` (workaround do bug #5391 do NetBird) vira uma imagem construída
# com dockerTools em vez de um Dockerfile solto no diretório do compose.
{
  lib,
  config,
  inputs,
  ...
}:

let
  inherit (lib) mkIf mkMerge;

  cfg = config.selfHost;
  data = n: "${cfg.dataDir}/${n}";
  secrets = n: "${cfg.secretsDir}/${n}";

  # `pkgs` não existe no nível do flake-parts e `hosts.omega.nixos` precisa ser
  # um attrset estático (o tipo deferredModule não aceita função), então a
  # imagem é montada a partir do nixpkgs do próprio flake.
  hostPkgs = inputs.nixpkgs.legacyPackages.${config.hosts.omega.system};

  # `streamLayeredImage` recebe os mesmos atributos que `buildLayeredImage`
  # (por isso o `builder` como parâmetro): assim a imagem é enviada direto
  # para o docker em runtime, sem passar pelo Nix store.
  nfthackImage =
    pkgs: builder:
    let
      script = pkgs.writeShellScript "nfthack" ''
        # Workaround para o bug do NetBird (issue #5391): o exit node com rota
        # 0.0.0.0/0 não recebe a regra de accept no nftables, então todo o
        # tráfego vindo de wt0 é bloqueado. Aplica a regra em loop (idempotente).
        RULE="ip netbird netbird-rt-fwd ip daddr 0.0.0.0/0 accept"

        echo "nfthack: aguardando as chains do netbird no namespace..."
        while true; do
          if nft list chain ip netbird netbird-rt-fwd >/dev/null 2>&1; then
            if ! nft list chain ip netbird netbird-rt-fwd 2>/dev/null | grep -q 'daddr 0\.0\.0\.0/0 accept'; then
              nft add rule $RULE && echo "nfthack: regra aplicada"
            fi
          fi
          sleep 15
        done
      '';
    in
    let
      # `contents` espera diretórios; writeShellScript devolve um arquivo.
      # linkFarm embrulha o script num diretório com o caminho /bin/nfthack.
      root = pkgs.linkFarm "nfthack-root" { "bin/nfthack" = script; };
    in
    builder {
      name = "nfthack";
      tag = "latest";
      contents = [
        root
        pkgs.nftables
      ];
      config = {
        Cmd = [ "/bin/nfthack" ];
        Env = [ "PATH=${pkgs.nftables}/bin" ];
      };
      maxLayers = 6;
    };
in
{
  config.hosts.omega.nixos = mkMerge [
    (mkIf cfg.enable.gluetun {
      virtualisation.oci-containers.containers = {
        gluetun = {
          image = "qmcgaw/gluetun:latest";
          autoStart = true;

          capabilities.NET_ADMIN = true;
          devices = [ "/dev/net/tun:/dev/net/tun" ];

          # Sem option `sysctls` no módulo oci-containers: vai por extraOptions.
          extraOptions = [
            "--sysctl"
            "net.ipv4.ip_forward=1"
            "--sysctl"
            "net.ipv4.conf.all.src_valid_mark=1"
            # rp_filter desligado: os peers entram por wt0 e saem pela rota
            # default da VPN; com reverse path filtering o kernel descarta o
            # retorno e o exit node "conecta mas não navega".
            "--sysctl"
            "net.ipv4.conf.all.rp_filter=0"
            "--sysctl"
            "net.ipv4.conf.default.rp_filter=0"
          ];

          environmentFiles = [ (secrets "gluetun.env") ];

          volumes = [ "${data "gluetun"}:/gluetun" ];

          ports = [
            "8888:8888/tcp" # proxy HTTP
            "8388:8388/tcp" # shadowsocks
            "8388:8388/udp"
            "8000:8000/tcp" # control server
          ];
        };

        gluetun-webui = {
          image = "scuzza/gluetun-webui:latest";
          autoStart = true;
          dependsOn = [ "gluetun" ];
          ports = [ "8001:3000/tcp" ];
          environment.GLUETUN_CONTROL_URL = "http://127.0.0.1:8000";
          environmentFiles = [ (secrets "gluetun-webui.env") ];
        };
      };

      systemd.tmpfiles.rules = [
        "d ${data "gluetun"} 0755 root root - -"
        "d ${data "netbird-client"} 0755 root root - -"
      ];
    })

    (mkIf (cfg.enable.gluetun && cfg.enable.netbirdClient) {
      virtualisation.oci-containers.containers = {
        # Node da malha. Compartilha o namespace do gluetun: é o que faz o
        # wt0 nascer dentro do container da VPN.
        netbird-client = {
          image = "netbirdio/netbird:latest";
          autoStart = true;
          dependsOn = [ "gluetun" ];

          capabilities = {
            NET_ADMIN = true;
            SYS_ADMIN = true;
            SYS_RESOURCE = true;
          };
          devices = [ "/dev/net/tun:/dev/net/tun" ];
          extraOptions = [
            "--network"
            "container:gluetun"
          ];

          environment = {
            # IoT no namespace compartilhado: o roteamento legado reduz o
            # conflito de rota default com a WireGuard do ProtonVPN.
            NB_USE_LEGACY_ROUTING = "true";
          };
          environmentFiles = [ (secrets "netbird-client.env") ];

          volumes = [ "${data "netbird-client"}:/var/lib/netbird" ];
        };

        nfthack = {
          # `image` precisa ser string; o conteúdo vem do Nix via imageStream,
          # que evita colocar o tar da imagem no store.
          image = "nfthack:latest";
          imageStream = nfthackImage hostPkgs hostPkgs.dockerTools.streamLayeredImage;
          autoStart = true;
          dependsOn = [ "gluetun" ];
          capabilities.NET_ADMIN = true;
          extraOptions = [
            "--network"
            "container:gluetun"
          ];
        };
      };
    })
  ];
}
