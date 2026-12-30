# AI Models

- Check the latest releases across model families. Unless I say otherwise, prefer the newest model that meets my
  requirements.
- Verify and state the base model's release date. Give any fine-tune or quantization date separately.

## tiny-local

- If `tiny-local` is missing, install its weights and llama.cpp with `python3 install/tiny-local.py` from the chezmoi
  source. Apply the OpenCode config and plugin. Test with fictional data.
- Optimize for the host. Verify Metal on Apple Silicon or Vulkan on the Steam Deck, compare speed and memory with
  a representative prompt, and preserve the 256K context with Q8 key and value caches. Verify idle shutdown.
- To replace the model, update `aiModels.tinyLocal` in `.chezmoidata.toml` and repeat setup. Keep the alias stable.
