{ super }:

{ src }:

super.buildTree {
  inherit src;
  getContent = paths: name:
    let
      subPath = builtins.concatStringsSep "/" (paths ++ [ "${name}.nix" ]);
    in
    import (src + "/${subPath}");
}
