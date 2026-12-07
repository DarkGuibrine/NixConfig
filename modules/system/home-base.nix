{ lib, ... }:
{
  flake.modules.homeManager.base = {
    home = {
      stateVersion = lib.mkDefault "25.11";
      fileOverlapResolution = lib.mkDefault "override";
      backupFileExtension = lib.mkDefault "bak";
    };
  };
}
