_: {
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
    };
}
