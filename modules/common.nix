{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.agenix.nixosModules.default
  ];

  nixpkgs = {
    config.allowUnfree = true;
    overlays = import ../overlays { inherit inputs; };
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      nix-path = config.nix.nixPath;
      substituters = [ "https://cache.nixos-cuda.org" ];
      trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  # Only what root or a broken user profile would also need.
  # Personal tools belong in ../home.
  environment.systemPackages = with pkgs; [
    curl
    wget
    inputs.agenix.packages.${stdenv.hostPlatform.system}.default
  ];

  environment.variables.CGO_ENABLED = "1";

  programs.git = {
    enable = true;
    config.init.defaultBranch = "main";
  };

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  home-manager = {
    useGlobalPkgs = true;
    users.sam = import ../home;
  };
}
