{ haumea, super }:

{
  src,
  loader ? haumea.lib.loaders.default,
  inputs ? { },
  transformer ? [ ],
}:

let
  attrs = haumea.lib.load {
    inherit
      src
      inputs
      loader
      transformer
      ;
  };

  tree = super.buildTree {
    inherit src;
    getContent =
      paths: name:
      let
        obj = builtins.foldl' (acc: key: acc.${key} or { }) attrs paths;
      in
      obj.${name} or null;
  };
in

{
  inherit attrs tree;
}
