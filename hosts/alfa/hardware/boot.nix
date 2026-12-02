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

      environment.etc."cachyos-eac-ca.crt".source = pkgs.systemd-boot-cachyos-signed.certificate;

      boot = {
        kernelPackages = pkgs.linuxPackages_cachyos;

        loader = {
          timeout = 3;
          efi.canTouchEfiVariables = true;
          systemd-boot = {
            enable = true;
            configurationLimit = 6;
            # Assina as gerações normais; a do EAC já vem assinada pela CachyOS.
            extraInstallCommands = ''
              ${pkgs.findutils}/bin/find /boot/EFI/nixos -name '*-bzImage' ! -name '*eac*' \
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
