{ lib }:
let
  tree = lib.load { src = ../__fixtures__/deep; };
in
lib.toAttrset tree