{
  hosts.Alfa.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      colors = config.lib.stylix.colors;
      inherit (config.networking) hostName;
      resolution = "1920x1080";
      menuWallpaper =
        pkgs.runCommand "limine-wallpaper.jpg" { nativeBuildInputs = [ pkgs.imagemagick ]; }
          ''
            magick ${../../roles/desktop/theme/wallpaper.jpg} \
              -auto-orient \
              -resize ${resolution}^ \
              -gravity center -extent ${resolution} \
              -strip -sampling-factor 4:2:0 -quality 88 \
              $out
          '';
      memtest = pkgs.memtest86plus.efi;
      memtestDest = "efi/memtest86plus/mt86plus.efi";
      memtestHash = pkgs.runCommand "memtest86plus-blake2b" { } ''
        b2sum -l 512 ${memtest} | cut -d' ' -f1 > $out
      '';
    in
    {
      stylix.targets.limine.image.override = toString menuWallpaper;

      environment.systemPackages = with pkgs; [
        efibootmgr
        sbctl
      ];

      boot = {
        kernelPackages = pkgs.linuxPackages_cachyos;

        loader = {
          timeout = 3;
          systemd-boot.enable = lib.mkForce false;
          efi.canTouchEfiVariables = true;

          limine = {
            enable = true;
            efiSupport = true;
            maxGenerations = 10;
            inherit resolution;
            validateChecksums = true;
            panicOnChecksumMismatch = true;
            enrollConfig = true;
            enableEditor = false;
            secureBoot = {
              enable = true;
              autoGenerateKeys = true;
              autoEnrollKeys.enable = true;
            };

            style = {
              interface = {
                inherit resolution;
                branding = "${hostName} | NixOS";
                brandingColor = colors.base0D;
                helpColor = colors.base03;
                helpColorBright = colors.base0A;
              };
              graphicalTerminal = {
                font.scale = "2x2";
                margin = 96;
                marginGradient = 32;
              };
            };

            extraConfig = ''
              terse: yes
              mouse: no
            '';
            additionalFiles."${memtestDest}" = memtest;
            extraEntries = ''
              /Ferramentas
              /Memtest86+
              protocol: efi
              path: boot():/${memtestDest}#${lib.fileContents memtestHash}
            '';
          };
        };
      };
    };
}
