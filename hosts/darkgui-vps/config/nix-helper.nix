{
  pkgs,
  ...
}:
{
  ## Nix / nh compartilhados (mods/nixos/nix.nix)
  mods.nix = {
    package = pkgs.lixPackageSets.stable.lix;
    allowUnfree = true;
    nh = true;
  };
}
