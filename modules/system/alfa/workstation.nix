{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      # Deixar em modo somente monitoramento na GUI (CPU governor = "Ignore").
      services.lact.enable = true;

      fonts.fontDir.enable = true;
      fonts.fontconfig.enable = true;
      fonts.packages = with pkgs; [
        nerd-fonts.ubuntu-mono
        nerd-fonts.dejavu-sans-mono
        nerd-fonts.fira-code
        nerd-fonts.overpass
        noto-fonts
        liberation_ttf
        dejavu_fonts
      ];

      services.hardware.openrgb = {
        enable = true;
        motherboard = "amd";
        package = pkgs.openrgb-with-all-plugins;
      };

      services.fwupd.enable = true;
    };
}
