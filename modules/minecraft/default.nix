{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  dataDir = "/srv/minecraft/default";

  modpack = pkgs.fetchPackwizModpack {
    src = ./modpacks/default;
    packHash = "sha256-huco12rrIUC3FHgLKSCXCheUpHHE6NjQwDyUaDbHXGI=";
  };

  fabricServer = pkgs.fabricServers.fabric-26_2.override {
    jre_headless = pkgs.openjdk25_headless;
  };

  # Fork that forwards stdin to the Minecraft server, which makes the console
  # usable. The feature is only on the fork's master branch; its v0.2.11 tag is
  # the same commit as upstream's. Cargo.lock is unchanged, so the cargoHash
  # from nixpkgs still applies.
  lazymc = pkgs.lazymc.overrideAttrs {
    src = pkgs.fetchFromGitHub {
      owner = "Ceddicedced";
      repo = "lazymc";
      rev = "0bac28b6134fb70c5fb0d107ce6c2ae04bd1550b";
      hash = "sha256-xQ7O5Y4dnRhpN3WPa2tX3yWVgZmEVuWd0e8u8iraBuY=";
    };
  };

  lazymcConfig = (pkgs.formats.toml { }).generate "lazymc.toml" {
    public = {
      address = "127.0.0.1:25565";
      # Shown to clients while the server sleeps. Update both together:
      # https://minecraft.wiki/w/Protocol_version
      version = "26.2";
      protocol = 776;
    };
    server = {
      address = "127.0.0.1:25566";
      directory = dataDir;
      command = "${lib.getExe fabricServer} -Xmx2G -Xms1G";
    };
    join.methods = [
      "hold"
      "kick"
    ];
    config.version = "0.2.11";
  };
in
{
  imports = [ inputs.nix-minecraft.nixosModules.minecraft-servers ];
  nixpkgs.overlays = [ inputs.nix-minecraft.overlay ];

  systemd.services.minecraft-server-default.serviceConfig.RestrictAddressFamilies = lib.mkForce [
    "AF_UNIX"
    "AF_INET"
    "AF_INET6"
    "AF_NETLINK"
  ];

  services.minecraft-servers = {
    enable = true;
    eula = true;
    openFirewall = true;

    servers.default = {
      enable = true;
      restart = "no";
      package = pkgs.writeShellApplication {
        name = "start-lazymc";
        runtimeInputs = [ lazymc ];
        text = "lazymc";
      };
      symlinks = {
        "mods" = "${modpack}/mods";
        "lazymc.toml" = lazymcConfig;
      };
      serverProperties = {
        motd = "Sam's Minecraft Server";
        white-list = true;
        enforce-whitelist = true;
        difficulty = "hard";
        level-seed = 3368699220760197849;
      };
    };
  };
}
