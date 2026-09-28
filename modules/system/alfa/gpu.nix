{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      # Arc B570 = Battlemage G21 (8086:e20c), driver `xe`.
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
          intel-compute-runtime
          # Camada Vulkan do MangoHud. Registra VK_LAYER_MANGOHUD
          # globalmente para que o gamescope (via --mangoapp) e o Steam
          # encontrem o overlay. Só é ativado quando o app pede.
          mangohud
        ];
        # Sem isto o VAAPI não existe em binários 32-bit (Wine/Proton).
        # vpl-gpu-rt fica de fora: `meta.platforms` dele é só x86_64-linux.
        extraPackages32 = with pkgs.pkgsi686Linux; [
          intel-media-driver
        ];
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";

        # O ANV anuncia por padrão 75% da RAM como heap de sistema Vulkan
        # (≈23 GiB aqui contra 9.9 GiB de VRAM). Isso convida o driver e o
        # jogo a despejar textura/textura comprimida em RAM via PCIe, que é
        # ordens de grandeza mais lento que VRAM. Reduzindo o heap de sistema
        # a 50% (~15 GiB) o balanço fica mais próximo da VRAM real.
        # Ganho não quantificado em fonte oficial — meça com `vulkaninfo`
        # e com o contador de VRAM do MangoHud antes/depois.
        ANV_SYS_MEM_LIMIT = "50";
      };

      environment.systemPackages = with pkgs; [
        intel-gpu-tools
        nvtopPackages.full
        mesa-demos
      ];

      # DSB (Display State Buffer) é o default do driver (`enable_dsb=true`,
      # confirmado em `modinfo xe`): o scanout alterna entre dois buffers, o
      # que aumenta largura de banda e reduz latência de troca de frame.
      # O override para 0 é um workaround de flicker sem documentação oficial
      # para Battlemage — se você não vê flicker, remova esta linha: é o
      # ganho mais direto disponível no driver xe.
      #
      # FBC (frame buffer compression) NÃO é mexido aqui: o default é -1
      # (decisão por chip) e é feature de economia de energia, não de FPS.
      # As flags que apareciam como `xe.enable_fbc=0` vinham deste arquivo e
      # foram removidas por não terem efeito em desempenho.
      boot.kernelParams = [ "xe.enable_dsb=0" ];
    };
}
