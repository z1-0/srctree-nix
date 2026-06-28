{ ... }:

let
  traverse = import ./traverse.nix { };
in

f: traverse f
