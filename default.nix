{ lib, haumea }:

{
  build = import ./src/build.nix { inherit lib; haumea = haumea.lib; };
  toAttrset = import ./src/toAttrset.nix { };
  traverse = import ./src/traverse.nix { };
  map = import ./src/map.nix { };
  filter = import ./src/filter.nix { };
  fold = import ./src/fold.nix { };
  flatten = import ./src/flatten.nix { };
}
