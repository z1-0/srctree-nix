{ haumea, super, ... }:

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

  tree = super.toTree { inherit src attrs; };
in

{
  inherit attrs tree;
}
