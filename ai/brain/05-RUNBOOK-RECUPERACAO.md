# 05 · Runbook de Recuperação e Restore

Voltar ao [[00-INDEX]]. Contexto → [[01-ARQUITETURA-E-HOSTS]].

## Chaves que não podem ser perdidas

- `/etc/ssh/ssh_host_*` (Alfa e omega): é a identidade usada pelo `sops-nix` (`alfa_host`/`omega`) para decriptar os arquivos em `secrets/`. No omega vão criptografadas para o Proton Drive/Dropbox (`host-secrets-backup`, 30 dias) junto com `/var/lib/rclone/rclone.conf`; guarde também uma cópia offline criptografada dessas chaves.
- `/var/lib/sbctl` (Alfa): chaves do Secure Boot usadas para assinar kernels e `systemd-boot`. Sem elas, uma reinstalação/upgrade de kernel pode não dar boot com Secure Boot ativo.
- Chaves age dos administradores (`darkgui`, `u0_a369`, `gui_alfa` e afins): mantenha pelo menos uma cópia offline. Nunca versione chaves privadas no repositório; elas são necessárias para decifrar `secrets/*.yaml` e o arquivo `host-secrets-*.tar.gz.age`.

## Reconstrução de host

1. **Alfa (`x86_64-linux`):** reinstale com o `nixos-anywhere`/instalador e aplique o flake; o kernel/initrd é assinado no `extraInstallCommands` do `systemd-boot`. Verifique `sbctl status` e `sbctl verify` após o primeiro boot.
2. **Omega (`aarch64-linux`):** recrie o disco via `disko` (`zroot` com os datasets de `hosts/omega`), baixe o `host-secrets-*.tar.gz.age` mais recente de `proton:backups/host-secrets` (ou Dropbox) e decifre com uma chave age administradora para restaurar `/etc/ssh/ssh_host_*` e `/var/lib/rclone/rclone.conf` antes de rodar `just omega` do Alfa (build remoto nativo).
3. **Antes de qualquer troca:** `just check` local e `nix flake check --no-build --all-systems`; nunca aplique Alfa e omega no mesmo switch.
4. **Rede/DNS:** `dns-server` precisa subir antes dos containers NetBird (`After/Requires = dns-server.service`); mantenha `22/tcp` público no omega como acesso de emergência.

## Restore de dados (Restic/Backrest)

- Repositório Restic do omega: `rclone:proton:backups-restic`, diário às 05:00; snapshots inspecionáveis pelo **Backrest** em `https://backups.darkgui.com.br` (`wt0-only`, login `admin`; hash bcrypt em `secrets/backrest.yaml`).
- O repositório `proton-backups` é declarado em `hosts/omega/services/backrest.nix` via `BACKREST_EXTERNAL_CONFIG` (somente-leitura na UI; senha via `LoadCredential` de `vault_mirror/backup_passphrase`). Para mudar repo/planos, altere o Nix e faça `just omega`. Restores da UI devem ir para `/var/lib/backrest/restores`.
- **Segunda cópia:** `/var/backups/restic-mirror` no omega (sincronizada do Proton diariamente às 07:30) e no Alfa (puxada por `restic-mirror-pull.timer` às 08:15 via SSH/NetBird, com marcador `.mirror-ok` fresco). Restore local: `restic --repo /var/backups/restic-mirror --password-file /run/secrets/vault_mirror/backup_passphrase snapshots --no-lock` (ou `restore`).
- **Primeiro restore drill — 2026-12-25:** snapshot `91e474718807db6b6c6be00c0889a047099e6bd450c02c86f22956a44e9c0d1d`; `POST /v1.Backrest/Restore` (`planId=manual-restore`) restaurou `/var/backup/miniflux/miniflux.sql` em `/var/lib/backrest/restores/drill-2026-12-25`; operação `14` concluiu `STATUS_SUCCESS`, `sha256` `7744f9bc…` idêntico ao arquivo de origem (39.585 bytes); cópia temporária removida depois.
- Checklist do drill (repetir trimestralmente): listar snapshots → restaurar um arquivo pequeno para `/var/lib/backrest/restores` → comparar sha256 → restaurar dump de banco (PostgreSQL do OxiCloud/Miniflux/Atuin) em ambiente temporário → confirmar que o Restic continua o próximo ciclo agendado e que `backup_last_success_timestamp_seconds` avança no Grafana.
- `/var/lib/victoriametrics` e `/var/lib/victorialogs` ficam fora do Restic por volume/volatilidade (ADR); os dados de aplicação e configuração essencial estão no escopo.
- `host-secrets-backup` (03:30): Proton/Dropbox guardam `/etc/ssh/ssh_host_*` + `/var/lib/rclone/rclone.conf` em `.age` (30d); sentinelas `proton:backups/_status/*.txt` registram o último envio de cada job.

## Segredos (sops)

- Nunca decripte ou copie valores para `ai/brain/` ou para o `/nix/store`.
- Para adicionar uma chave: declare o nome em `sops.secrets."..."` + `sops.templates`/`environmentFile`, cadastre o valor no arquivo do host e rode `sops updatekeys secrets/<host>.yaml` quando mudar destinatários.
- Se perder uma chave age administradora, remova-a do `.sops.yaml`, rode `sops updatekeys` e preserve o acesso de uma identidade de recovery.

## Pendências conhecidas

- Backup offline das chaves Secure Boot (`/var/lib/sbctl`) e das chaves age administradoras ainda é manual (ver [[04-ROADMAP-E-AUDITORIA]]). Chaves de host do omega já são copiadas criptografadas em `host-secrets-backup`.
- `miniflux/admin_password` separada do `technitium/admin_password` ainda depende de cadastrar o novo segredo no sops.
- Chave age `key3` sem dono conhecido: identificar ou revogar.
