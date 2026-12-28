{ pkgs }:

import ./python.nix {
  inherit pkgs;
  cuda = true;
}
