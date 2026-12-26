_: {
  flake.modules.homeManager.desktop-social = _: {
    programs.nixcord.config.plugins.sunbird = {
      desktop-themes = {
        enable = true;
        theme = "Catppuccin Mocha";
      };
      call-timer.enable = true;
      silent-typing.enable = true;
      clear-urls.enable = true;
      translate = {
        enable = true;
        target = "pt";
      };
      fix-embeds = {
        enable = true;
        customInstagramDomain = "www.oginstagram.com";
        customRules = "reddit.com=rxddit.com";
      };
      text-replace.enable = true;
      view-raw.enable = true;
      no-reply-mention.enable = true;
      read-all.enable = true;
      hide-composer-buttons.enable = true;
      member-count.enable = true;
      taptap.enable = true;
      message-logger = {
        enable = true;
        keepAcrossRestarts = true;
      };
      permissions-viewer.enable = true;
      platform-indicators.enable = true;
      relationship-notifier.enable = true;
      reviewdb.enable = true;
      server-details.enable = true;
      copy-user-urls.enable = true;
      game-activity-toggle.enable = true;
      no-ads.enable = true;
      no-telemetry.enable = true;
      pin-dms.enable = true;
      reverse-image-search.enable = true;
      server-list-indicators.enable = true;
      unsuppress-embeds.enable = true;

      collapse-channels.enable = true;
      fakenitro.enable = true;
      silent-message-toggle.enable = true;
      always-expand-roles.enable = true;
      gif-provider-switcher.enable = true;
    };
  };
}
