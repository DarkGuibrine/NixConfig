let
  host = "127.0.0.1";
  port = 8080;

  # Parâmetros de sampling e decoding especulativo para coding
  codingParams = {
    temp = "0.1";
    top-p = "0.95";
    top-k = "40";
    repeat-penalty = "1.1";
    # Draftless n-gram speculative decoding: acelera refatoração/edição sem gastar VRAM extra
    spec-type = "ngram-mod";
  };
in
{
  inherit host port codingParams;
  apiBaseUrl = "http://${host}:${toString port}/v1";
  defaultCtxSize = 32768;

  # Equivalentes GGUF baixados sob demanda do HuggingFace pelo router do llama-server
  catalog = [
    {
      id = "qwen3.5-9b";
      displayName = "Qwen3.5 9B (Local Vulkan)";
      preset = {
        hf-repo = "unsloth/Qwen3.5-9B-GGUF:Q4_K_M";
        alias = "qwen3.5:9b";
        temp = "0.6";
        top-p = "0.95";
        top-k = "20";
        repeat-penalty = "1.05";
      };
    }
    {
      id = "qwen3-14b";
      displayName = "Qwen3 14B (Local Vulkan)";
      preset = {
        hf-repo = "bartowski/Qwen_Qwen3-14B-GGUF:IQ4_XS";
        alias = "qwen3:14b";
        ctx-size = "16384";
        temp = "0.6";
        top-p = "0.95";
        top-k = "20";
        repeat-penalty = "1.1";
      };
    }
    {
      id = "qwen3-8b";
      displayName = "Qwen3 8B (Local Vulkan)";
      preset = {
        hf-repo = "Qwen/Qwen3-8B-GGUF";
        hf-file = "Qwen3-8B-Q4_K_M.gguf";
        alias = "qwen3:8b";
        temp = "0.6";
        top-p = "0.95";
        top-k = "20";
        repeat-penalty = "1.1";
      };
    }
    {
      id = "qwen3.5-4b";
      displayName = "Qwen3.5 4B (Ultra-Rápido)";
      preset = {
        hf-repo = "unsloth/Qwen3.5-4B-GGUF:Q4_K_M";
        alias = "qwen3.5:4b";
        temp = "0.6";
        top-p = "0.95";
        top-k = "20";
        repeat-penalty = "1.05";
      };
    }
    # MoE híbrido (30.5B totais / 3.3B ativos por token): atenção na VRAM + experts na RAM DDR4
    {
      id = "qwen3-coder-30b-a3b";
      displayName = "Qwen3 Coder 30B-A3B MoE (Híbrido VRAM+RAM)";
      preset = {
        hf-repo = "ggml-org/Qwen3-Coder-30B-A3B-Instruct-GGUF:Q4_K_M";
        alias = "qwen3-coder:30b-a3b";
      }
      // codingParams;
    }
    {
      id = "qwen2.5-coder-14b";
      displayName = "Qwen2.5 Coder 14B (Local Vulkan)";
      preset = {
        hf-repo = "bartowski/Qwen2.5-Coder-14B-Instruct-GGUF";
        hf-file = "Qwen2.5-Coder-14B-Instruct-IQ4_XS.gguf";
        alias = "qwen2.5-coder:14b";
      }
      // codingParams;
    }
    {
      id = "qwen2.5-coder-7b";
      displayName = "Qwen2.5 Coder 7B (Local Vulkan)";
      preset = {
        hf-repo = "Qwen/Qwen2.5-Coder-7B-Instruct-GGUF";
        hf-file = "qwen2.5-coder-7b-instruct-q4_k_m.gguf";
        alias = "qwen2.5-coder:7b";
      }
      // codingParams;
    }
    {
      id = "qwen2.5-coder-3b";
      displayName = "Qwen2.5 Coder 3B (Local Vulkan)";
      preset = {
        hf-repo = "Qwen/Qwen2.5-Coder-3B-Instruct-GGUF";
        hf-file = "qwen2.5-coder-3b-instruct-q4_k_m.gguf";
        alias = "qwen2.5-coder:3b";
      }
      // codingParams;
    }
    {
      id = "qwen2.5-coder-1.5b";
      displayName = "Qwen2.5 Coder 1.5B (Local Vulkan)";
      preset = {
        hf-repo = "Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF";
        hf-file = "qwen2.5-coder-1.5b-instruct-q4_k_m.gguf";
        alias = "qwen2.5-coder:1.5b";
      }
      // codingParams;
    }
    {
      id = "deepseek-r1-8b";
      displayName = "DeepSeek R1 0528 8B (Raciocínio)";
      preset = {
        hf-repo = "bartowski/deepseek-ai_DeepSeek-R1-0528-Qwen3-8B-GGUF:Q4_K_M";
        alias = "deepseek-r1:8b";
        temp = "0.6";
        top-p = "0.95";
        top-k = "20";
      };
    }
    {
      id = "gemma4-12b";
      displayName = "Gemma 4 12B (Multimodal/PT-BR)";
      preset = {
        hf-repo = "ggml-org/gemma-4-12B-it-GGUF:Q4_K_M";
        alias = "gemma4:12b";
        ctx-size = "16384";
        temp = "1.0";
        top-p = "0.95";
        top-k = "64";
      };
    }
    {
      id = "gemma4-e4b";
      displayName = "Gemma 4 E4B (Multimodal Rápido)";
      preset = {
        hf-repo = "ggml-org/gemma-4-E4B-it-GGUF:Q4_K_M";
        alias = "gemma4:e4b";
        temp = "1.0";
        top-p = "0.95";
        top-k = "64";
      };
    }
    {
      id = "qwen3-embedding-0.6b";
      displayName = null;
      preset = {
        hf-repo = "Qwen/Qwen3-Embedding-0.6B-GGUF:Q8_0";
        alias = "qwen3-embedding:0.6b";
        embeddings = "true";
        ctx-size = "8192";
      };
    }
  ];
}
