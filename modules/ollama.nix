{ lib, pkgs, ... }:

{
  services.ollama = {
    enable = true;
    # Hosts with a supported GPU override this with an accelerated build.
    package = lib.mkDefault pkgs.unstable.ollama;
    # OLLAMA_ORIGINS is left unset on purpose: the default already allows
    # localhost, and "*" lets any website reach the API from a browser.
  };
}
