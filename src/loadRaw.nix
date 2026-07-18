{ super }:

{ src }:

super.buildTree {
  inherit src;
  getContent = paths: name: import (src + "/${builtins.concatStringsSep "/" paths}/${name}.nix");
}
