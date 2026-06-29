{ lib }:
let
  tree = lib.load { src = ../__fixtures__/empty; };
in
tree.type == "dir" && tree.children == []