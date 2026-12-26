{ config, pkgs, ... }:

let
  # Frigate fills in {FRIGATE_*} from the environment at runtime.
  mkTapoCamera = host: {
    detect.enabled = false;
    onvif = {
      inherit host;
      port = 2020;
      user = "{FRIGATE_TAPO_USER}";
      password = "{FRIGATE_TAPO_PASSWORD}";
    };
    ffmpeg.inputs = [
      {
        path = "rtsp://{FRIGATE_TAPO_USER}:{FRIGATE_TAPO_PASSWORD}@${host}:554/stream1";
        roles = [ "record" ];
      }
    ];
    record = {
      enabled = true;
      retain = {
        days = 1;
        mode = "all";
      };
    };
  };
in
{
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      vpl-gpu-rt
    ];
  };

  services.frigate = {
    enable = true;
    hostname = "homeserver.local";

    # The real values only exist at runtime, so give the build-time config
    # check placeholders.
    preCheckConfig = ''
      export FRIGATE_TAPO_USER=placeholder
      export FRIGATE_TAPO_PASSWORD=placeholder
    '';

    settings = {
      mqtt.enabled = false;
      ffmpeg = {
        hwaccel_args = "preset-vaapi";
        output_args.record = "preset-record-generic-audio-aac";
      };
      cameras = {
        tapo_c200_1 = mkTapoCamera "192.168.40.168";
        tapo_c210_2 = mkTapoCamera "192.168.40.169";
      };
    };
  };

  age.secrets.frigate-env.file = ../../secrets/frigate-env.age;

  systemd.services.frigate.serviceConfig = {
    SupplementaryGroups = [
      "render"
      "video"
    ];
    EnvironmentFile = [ config.age.secrets.frigate-env.path ];
  };

  services.nginx.enable = true;
  networking.firewall.allowedTCPPorts = [ 80 ];
}
