{
  flake.modules.nixos.omega =
    { lib, ... }:
    {
      boot = {
        supportedFilesystems = [ "zfs" ];
        zfs.forceImportRoot = false;
        extraModprobeConfig = ''
          options zfs zfs_arc_min=1073741824 zfs_arc_max=4294967296
        '';
      };

      # ZFS exige hostId estável; o perfil server (srvos) define null.
      networking.hostId = lib.mkForce "ec1e3fc6";

      services.zfs = {
        autoScrub.enable = true;
        trim.enable = true;
      };
    };
}
