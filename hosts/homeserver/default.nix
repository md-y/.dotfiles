{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./dns.nix
    ./frigate.nix
    ../../modules/ssh-server.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.networkmanager.enable = true;

  time.timeZone = "America/Chicago";

  users.users.sam = {
    isNormalUser = true;
    description = "sam";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  # The NixOS release this machine was installed with. Do not change it when
  # upgrading; see `man configuration.nix`.
  system.stateVersion = "26.05";
}
