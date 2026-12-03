_: {
  nixos.alfa =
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
            # Assina as gerações normais; a do EAC já vem assinada pela CachyOS.
            # O systemd-boot copia o kernel para /boot como `<hash>-…-bzImage.efi`,
            # por isso o glob precisa do sufixo `.efi` (sem ele nada era assinado).
            extraInstallCommands = ''
              ${pkgs.findutils}/bin/find /boot/EFI/nixos -name '*-bzImage.efi' ! -name '*eac*' \
                -exec ${pkgs.sbctl}/bin/sbctl sign -s {} +
            '';
          };
        };
      };

      chaotic.cachyos-eac.enable = true;

      specialisation.eac.configuration.boot.kernelPackages =
        lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
    };
}
