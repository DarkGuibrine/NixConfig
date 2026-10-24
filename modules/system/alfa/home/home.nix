{ lib, ... }:
{
  hosts.Alfa.home =
    { ... }:
    {
      home = {
        stateVersion = "25.11";
        fileOverlapResolution = "override";
        pointerCursor.enable = true;
        backupFileExtension = "bak";
      };

      programs.fish.enable = true;
      programs.fzf.enable = true;
      programs.eza.enable = true;
      programs.zoxide.enable = true;

      programs.git = {
        enable = true;
        settings = {
          user.email = "darkgui@protonmail.com";
          user.name = "DarkGui";
          credential.helper = "libsecret";
        };
      };

      programs.delta = {
        enable = true;
        enableGitIntegration = true;
      };

      # `settings` mescla com a paleta `base16` que o Stylix injeta.
      programs.starship = {
        enable = true;
        settings = lib.fromTOML (builtins.readFile ./starship/starship.toml);
      };

      programs.btop = {
        enable = true;
        extraConfig = builtins.readFile ./btop/btop.conf;
      };

      programs.lazygit.enable = true; # tema vem do Stylix
      programs.bat.enable = true;
      programs.cava.enable = true;
    };
}
