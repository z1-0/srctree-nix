{ haumea, super, ... }:

{
  src,
  loader ? haumea.lib.loaders.default,
  inputs ? { },
  transformer ? [ ],
}:

let
  redTree = haumea.lib.load {
    inherit
      src
      inputs
      loader
      transformer
      ;
  };

  greenTree = super.toTree { inherit src redTree; };
in

greenTree // { red = redTree; }
