{ pkgs, ... }:

{
  # WSL uses the GPU driver installed on Windows, so the hardware.nvidia
  # options do not apply here.
  wsl.useWindowsDriver = true;

  services.ollama.package = pkgs.unstable.ollama-cuda;
}
