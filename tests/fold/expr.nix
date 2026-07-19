{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
in
lib.alg.fold (acc: n: if n.type == "file" then acc + n.content else acc) 0 tree
