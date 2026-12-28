{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [ inputs.stylix.nixosModules.stylix ];

  stylix = {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/github-dark.yaml";
    polarity = "dark";

    # Stylix picks "gnome" on GNOME hosts, but can only theme Qt through qtct.
    targets.qt.platform = lib.mkForce "qtct";

    fonts.monospace = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
    };
  };
}
