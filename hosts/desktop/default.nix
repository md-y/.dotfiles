{
  imports = [
    ../../modules/wsl.nix
    ../../modules/wsl-nvidia.nix
    ../../modules/docker.nix
    ../../modules/ollama.nix
    ../../modules/minecraft
  ];

  system.stateVersion = "24.11";
}
