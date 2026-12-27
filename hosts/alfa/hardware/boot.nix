{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.alfa =
    {
      lib,
      pkgs,
      ...
    }:
    {
      environment.systemPackages = with pkgs; [
        efibootmgr
        sbctl
      ];

      boot = {
        kernelPackages = pkgs.linuxPackages_cachyos;

        loader = {
          timeout = 3;
          efi.canTouchEfiVariables = true;
          systemd-boot = {
            enable = true;
            configurationLimit = 6;
            # Geração que não chega ao boot-complete.target em 3 tentativas cai para a anterior.
            bootCounting = {
              enable = true;
              tries = 3;
            };
            extraInstallCommands = ''
              # `sbctl sign` só assina o primeiro argumento; `-exec ... +` junta
              # vários arquivos e deixa kernels novos sem assinatura.
              ${pkgs.findutils}/bin/find /boot/EFI/nixos -name '*-bzImage.efi' ! -name '*eac*' \
                -exec ${pkgs.sbctl}/bin/sbctl sign -s {} \;
            '';
          };
        };
      };

      chaotic.cachyos-eac.enable = true;

      specialisation.eac.configuration.boot.kernelPackages =
        lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;

      systemd = {
        services.sbctl-backup = {
          description = "Backup cifrado (age) das chaves Secure Boot em /var/lib/sbctl";
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          path = [
            pkgs.age
            pkgs.coreutils
            pkgs.gnutar
            pkgs.gzip
          ];
          serviceConfig = {
            Type = "oneshot";
            User = "root";
            UMask = "0077";
          };
          script = ''
            set -euo pipefail
            if [ ! -d /var/lib/sbctl ]; then
              exit 0
            fi
            install -d -m 0700 /var/backups
            tmp="/var/backups/sbctl-keys.tar.gz.age.tmp"
            trap 'rm -f "$tmp"' EXIT
            tar --acls --xattrs -czf - -C /var/lib sbctl \
              | age ${builtins.concatStringsSep " " (map (k: "-r ${k}") inventory.ageKeys)} -o "$tmp"
            mv "$tmp" /var/backups/sbctl-keys.tar.gz.age
          '';
        };

        timers.sbctl-backup = {
          description = "Backup semanal das chaves Secure Boot";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "weekly";
            Persistent = true;
            RandomizedDelaySec = "1h";
          };
        };
      };
    };
}
