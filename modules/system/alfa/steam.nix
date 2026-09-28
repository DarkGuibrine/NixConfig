{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          extraPackages = with pkgs; [
            # Steam roda isolada (FHS/bwrap): não enxerga o user env.
            mangohud_git
          ];
          extraCompatPackages = with pkgs; [
            proton-ge-bin
            proton-cachyos
          ];
        };
        gamemode = {
          enable = true;
          # cap_sys_nice é o que permite ao gamemoded aplicar nice negativo.
          # Sem ele `renice` abaixo é ignorado e o ganho se perde.
          enableRenice = true;
          settings = {
            # 10 => nice -10 aplicado ao jogo (o valor é negativado pelo
            # gamemoded). Precisa de enableRenice + usuário no grupo gamemode.
            general.renice = 10;
            # ioprio=0 = classe best-effort, prioridade máxima. Um jogo lendo
            # assets do ZFS passa a ter I/O preferencial sobre baloo, indexers
            # e docker. Este é o knob de I/O que mais importa com ZFS.
            general.ioprio = 0;
            cpu.governor = "performance";
          };
        };
        gamescope = {
          enable = true;
          capSysNice = true;
          enableWsi = true;
          # --mangoapp desenha o overlay como cliente Wayland separado em vez
          # de injetar hook no processo do jogo. Vantagens no NixOS: o
          # Proton/Wine dentro do FHS do Steam não precisa enxergar a env
          # var, e o overlay não aparece dentro do framebuffer capturado.
          # É o que o próprio `--help` do gamescope recomenda.
          args = [
            "--mangoapp"
            "--expose-wayland"
            "--adaptive-sync"
          ];
        };
      };
    };
}
