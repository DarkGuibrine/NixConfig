{
  # Serviços base presentes em absolutamente todas as máquinas
  nixos.services =
    { hostUser, pkgs, ... }:
    let
      syncUser = if hostUser != null then hostUser else "nixos";
    in
    {
      # NetBird - VPN Mesh (WireGuard-based)
      services.netbird.enable = true;

      # systemd-resolved evita corrida entre NetworkManager e openresolv no /etc/resolv.conf
      # e habilita Split-DNS / Match Domains nativos do NetBird via D-Bus.
      services.resolved.enable = true;

      # Firewall & Network
      networking = {
        networkmanager.dns = "systemd-resolved";
        nftables.enable = true;
        firewall.enable = true;
      };

      # Sincronização automática (fast-forward) de /etc/nixos com o Forgejo quando a árvore estiver limpa
      systemd = {
        services.nixos-git-sync = {
          description = "Sync /etc/nixos cleanly via git pull --ff-only";
          after = [
            "network-online.target"
            "netbird.service"
          ];
          wants = [ "network-online.target" ];
          unitConfig.ConditionPathIsDirectory = "/etc/nixos/.git";
          path = with pkgs; [
            coreutils
            git
            openssh
          ];
          environment.GIT_SSH_COMMAND = "${pkgs.openssh}/bin/ssh -o BatchMode=yes -o ConnectTimeout=10";
          serviceConfig = {
            Type = "oneshot";
            User = syncUser;
            WorkingDirectory = "/etc/nixos";
            NoNewPrivileges = true;
            PrivateTmp = true;
            PrivateDevices = true;
            ProtectSystem = "strict";
            ReadWritePaths = [ "/etc/nixos" ];
            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectControlGroups = true;
            RestrictSUIDSGID = true;
            LockPersonality = true;
            ExecStart = pkgs.writeShellScript "nixos-git-sync" ''
              set -euo pipefail

              if [ -e /etc/nixos/.git/index.lock ]; then
                echo "Pulando sync: lockfile Git ativo em /etc/nixos."
                exit 0
              fi

              if ! branch=$(git symbolic-ref --quiet --short HEAD); then
                echo "Pulando sync: HEAD desanexado ou operação Git em andamento."
                exit 0
              fi

              if [ -n "$(git status --porcelain)" ]; then
                echo "Pulando sync: há alterações locais pendentes em /etc/nixos."
                exit 0
              fi

              if ! git fetch --quiet origin; then
                echo "Aviso: falha temporária ao consultar origin; tentando novamente no próximo ciclo."
                exit 0
              fi

              upstream=$(git rev-parse --abbrev-ref --symbolic-full-name "@{u}" 2>/dev/null || true)
              if [ -z "$upstream" ]; then
                echo "Pulando sync: branch '$branch' sem upstream configurado."
                exit 0
              fi

              local_rev=$(git rev-parse HEAD)
              remote_rev=$(git rev-parse "$upstream")

              if [ "$local_rev" = "$remote_rev" ]; then
                exit 0
              fi

              if git merge-base --is-ancestor "$remote_rev" "$local_rev"; then
                echo "Aviso: /etc/nixos possui commits locais ainda não enviados para $upstream; mantendo estado local."
                exit 0
              fi

              if git merge --ff-only "$upstream"; then
                echo "/etc/nixos atualizado ($local_rev -> $remote_rev)."
              else
                echo "Aviso: divergência entre HEAD e $upstream; resolva manualmente com rebase/merge."
                exit 0
              fi
            '';
          };
        };

        timers.nixos-git-sync = {
          description = "Periodic fast-forward sync of /etc/nixos via Git";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnBootSec = "1m";
            OnUnitActiveSec = "5m";
            RandomizedDelaySec = "15s";
          };
        };
      };
    };
}
