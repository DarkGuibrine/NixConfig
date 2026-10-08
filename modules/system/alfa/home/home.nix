{ lib, ... }:
{
  hosts.Alfa.home =
    { ... }:
    {
      home = {
        stateVersion = "25.11";
        fileOverlapResolution = "override";
        pointerCursor.enable = true;
        # Sem isto, um arquivo órfão de uma geração antiga (ex.:
        # .config/fontconfig/conf.d/10-hm-fonts.conf) faz a ativação abortar em
        # checkLinkTargets e nenhum arquivo é linkado.
        backupFileExtension = "bak";
      };

      programs.fish.enable = true;
      programs.fzf.enable = true; # sem isto o Stylix não gera FZF_DEFAULT_OPTS

      programs.git = {
        enable = true;
        settings = {
          user.email = "darkgui@protonmail.com";
          user.name = "DarkGui";
          credential.helper = "libsecret";
        };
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
    };
}
