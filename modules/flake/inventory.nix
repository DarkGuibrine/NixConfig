{ lib, ... }:
let
  keys = {
    darkgui = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHr63aXlTSmorypxb689ApdqjEmyTKJbLtelYsvQpBdu darkgui@protonmail.com";
    phone = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJZyQIEUCZPUJBocZGx/MUq/WWRSP6O1+rOB2kWHV6Lm u0_a369@localhost";
    admin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd";
    gui_alfa = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBt8ohGbOnrYnmrBXIbun+TaDwQ+PFCqdoEas/vkY3qi gui@Alfa";
    omega_root = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHrTyOKfZTpfNywj/63+PvfE9rKt67sTnbe7ostVZrUP root@omega";
  };
in
{
  options.inventory = {
    domain = lib.mkOption {
      type = lib.types.str;
      default = "darkgui.com.br";
      description = "Domínio principal da infraestrutura self-hosted.";
    };

    netbirdCidr = lib.mkOption {
      type = lib.types.str;
      default = "100.64.0.0/10";
      description = "Faixa CGNAT / WireGuard usada pela malha NetBird.";
    };

    netbirdIps = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        omega = "100.104.151.223";
        alfa = "100.104.157.198";
      };
      description = "Mapeamento de hosts para seus respectivos IPs na malha NetBird.";
    };

    omegaPublicIp = lib.mkOption {
      type = lib.types.str;
      default = "163.176.158.134";
      description = "IP público IPv4 da VPS omega.";
    };

    sshKeys = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = keys;
      description = "Dicionário centralizado de chaves públicas SSH por dispositivo/usuário.";
    };

    beszelKey = lib.mkOption {
      type = lib.types.str;
      default = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOirILCEqhjEarlWAht2e0Tf5RT0iW1UIiQteYcoxRcn";
      description = "Chave pública SSH do Beszel Hub (omega) para autenticação nos agentes Beszel.";
    };

    authorizedKeys = {
      all = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = lib.attrValues keys;
        description = "Todas as chaves públicas SSH conhecidas na malha.";
      };
      workstation = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          keys.admin
          keys.darkgui
          keys.phone
          keys.gui_alfa
        ];
        description = "Chaves autorizadas em desktops/notebooks.";
      };
      server = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          keys.darkgui
          keys.phone
          keys.admin
          keys.gui_alfa
        ];
        description = "Chaves autorizadas em servidores/VPS.";
      };
    };

    ageKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "age1uwhqn9ha9f0knw2ksy4apr8304hrs4y7pyakp5s3ehzc0hjl8utslv5hhz" # darkgui
        "age1jmd04juk32yc90j8zflmccuggu48a00hwsmjruslddudl6hzyyhsepmphz" # u0_a369
        "age1q3aq029lpej4ns2d6f0ze3h5j6jk333mqlfyav087kw8sn5a0g6s5cqpdx" # key3
        "age16epccpnqed636fdhcegh2ty67f5vuyvlapl227x9c0t7rzp7c9rqf7dekc" # gui_alfa
        "age1xf9zad0h6qw8w47z7dzwx7ja2awvk7346hcpqhz28v3rh9nvys9savrx5n" # omega
      ];
      description = "Chaves públicas age autorizadas a descriptografar backups e artefatos.";
    };
  };
}
