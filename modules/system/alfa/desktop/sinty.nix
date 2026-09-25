{ config, lib, ... }:
{
  hosts.Alfa.nixos = lib.mkIf (config.desktop == "sinty") (
    { inputs, pkgs, ... }:
    {
      programs.singularity-desktop = {
        enable = true;

        excludePackages = with pkgs; [
          singularity-calculator
          singularity-music
          singularity-store
        ];

        greeter = {
          enable = true;
        };
      };

      environment.systemPackages = with pkgs; [ ];

      imports = [
        inputs.singularity-desktop.nixosModules.default
      ];
    }
  );
}
