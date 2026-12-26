{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.nixos-wsl.nixosModules.default
  ];

  wsl = {
    enable = true;
    defaultUser = "sam";
    wrapBinSh = true;
    extraBin = [
      {
        name = "bash";
        src = config.wsl.binShExe;
      }
    ];
  };

  # Needed by VS Code Remote: https://nix-community.github.io/NixOS-WSL/how-to/vscode.html
  programs.nix-ld.enable = true;

  systemd.services."wsl-mnt-guard" = {
    overrideStrategy = "asDropin";
    unitConfig.ConditionPathIsMountPoint = "/mnt/wsl";
    serviceConfig = {
      ExecStart = [
        ""
        "${pkgs.coreutils}/bin/true"
      ];
      ExecStop = [
        ""
        "-${pkgs.util-linux}/bin/mount --make-rslave /mnt/wsl"
      ];
    };
  };
}
