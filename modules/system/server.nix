# Perfil de servidor do srvos (watchdog do systemd, sem emergency mode, sem docs/fontes/xdg,
# daemon do Nix em batch/idle). Opt-outs abaixo preservam escolhas deste repo.
{ inputs, ... }:
{
  flake.modules.nixos.server =
    { lib, ... }:
    {
      imports = [ inputs.srvos.nixosModules.server ];

      # sudo-rs usa senha local definida com `passwd`; usuários imutáveis a apagariam.
      users.mutableUsers = lib.mkForce true;
      services.userborn.enable = false;

      # srvos desliga wait-online para bootar mais rápido; aqui NetBird, Traefik e backups
      # dependem do network-online.target refletir rede de fato pronta.
      systemd = {
        services.NetworkManager-wait-online.enable = lib.mkForce true;
        network.wait-online.enable = lib.mkForce true;
      };

      networking = {
        # Rede da VPS continua no stack atual; migrar para networkd é mudança à parte.
        useNetworkd = false;
        hostId = null;
        firewall.allowPing = lib.mkForce false;
      };

      # Só root confia no daemon (ver feature `nix`); srvos adicionaria @wheel.
      nix.settings = {
        trusted-users = lib.mkForce [ "root" ];
        min-free = lib.mkOverride 900 (2 * 1024 * 1024 * 1024);
        max-free = lib.mkOverride 900 (6 * 1024 * 1024 * 1024);
      };
    };
}
