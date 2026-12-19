_: {
  flake.modules.homeManager.desktop-social = _: {
    programs.nixcord.config.plugins.sunbird = {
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

      collapse-channels.enable = true;
      ctrl-enter-send.enable = true;
      fakenitro.enable = true;
      silent-message-toggle.enable = true;
      always-expand-roles.enable = true;
      gif-provider-switcher.enable = true;
    };
  };
}
