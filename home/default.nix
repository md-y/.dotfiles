{ pkgs, ... }:

{
  home = {
    stateVersion = "24.11";
    username = "sam";
    homeDirectory = "/home/sam";
  };

  systemd.user.startServices = "sd-switch";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    gh
    git-credential-oauth
    neovim
    tmux
    tree
    unzip
    xclip
    zip
    unstable.claude-code
  ];

  programs.git = {
    enable = true;
    ignores = [
      ".direnv/"
      ".envrc"
    ];
    settings = {
      user = {
        name = "md-y";
        email = "15069105+md-y@users.noreply.github.com";
      };
      # Keep tokens in memory for 6 hours instead of on disk in plaintext.
      credential.helper = [
        "cache --timeout 21600"
        "oauth -device"
      ];
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = import ./aliases.nix;
    siteFunctions.dec = builtins.readFile ./zsh/functions/dec.zsh;
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "virtualenv"
      ];
      custom = "${./zsh}";
      theme = "mdy";
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # Do not list every variable that changes when a shell loads.
    config.global.hide_env_diff = true;
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };
}
