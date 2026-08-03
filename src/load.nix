src:

let
  buildTree = import ./__buildTree.nix;
in

buildTree {
  inherit src;
  getContent = paths: name:
    let
      subPath = builtins.concatStringsSep "/" (paths ++ [ "${name}.nix" ]);
    in
    import (src + "/${subPath}");
}
