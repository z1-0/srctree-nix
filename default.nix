{ haumea }:

{
  load = import ./src/load.nix { inherit haumea; };
  toAttrset = import ./src/toAttrset.nix { };
  traverse = import ./src/traverse.nix { };
  map = import ./src/map.nix { };
  filter = import ./src/filter.nix { };
  fold = import ./src/fold.nix { };
  flatten = import ./src/flatten.nix { };
  leaves = import ./src/leaves.nix { };
}
