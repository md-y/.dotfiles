# Framework Laptop 13 (AMD Ryzen 7040 series)
{ inputs, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.framework-13-7040-amd
    ../../modules/gnome.nix
    ../../modules/ollama.nix
    ../../modules/stylix.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;

  time.timeZone = "America/Chicago";

  users.users.sam = {
    isNormalUser = true;
    description = "sam";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  home-manager.users.sam.home.packages = with pkgs; [
    unstable.code-cursor
    wl-clipboard
  ];

  # Lets binaries downloaded outside of Nix run, such as editor extensions.
  programs.nix-ld.enable = true;

  # Vulkan works on the integrated Radeon GPU, which ROCm does not support.
  services.ollama.package = pkgs.unstable.ollama-vulkan;

  system.stateVersion = "26.05";
}
