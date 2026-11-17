{
  config,
  lib,
  ...
}:
let
  inherit (config) desktop;
in
{
  roles.desktop.home =
    { inputs, pkgs, ... }:
    {
      imports = [ inputs.zen-browser.homeModules.default ];

      programs.zen-browser = {
        enable = true;
        nativeMessagingHosts = lib.mkIf (desktop == "kde") [
          pkgs.kdePackages.plasma-browser-integration
        ];

        profiles."Default Profile" = {
          id = 0;
          isDefault = true;
          path = "bjp5ke27.Default Profile";
          settings = {
            "intl.locale.requested" = "pt-BR";
            "gfx.webrender.all" = true;
            "media.ffmpeg.vaapi.enabled" = true;
            "widget.dmabuf.force-enabled" = true;
          };
        };
      };

      stylix.targets.zen-browser = {
        enableCss = true;
        profileNames = [ "Default Profile" ];
      };
    };
}
