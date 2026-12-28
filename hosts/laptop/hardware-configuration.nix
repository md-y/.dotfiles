# PLACEHOLDER: replace this whole file with the one the NixOS installer
# generates at /etc/nixos/hardware-configuration.nix. It only exists so that the
# flake evaluates before the laptop is installed. It will not boot.
{
  warnings = [
    "hosts/laptop/hardware-configuration.nix is a placeholder and will not boot. Replace it with the generated file."
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/PLACEHOLDER";
    fsType = "ext4";
  };
}
