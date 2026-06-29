{ lib }:
let
  tree = lib.load { src = ../__fixtures__/common; };
in
lib.alg.fold (acc: n: if n.type == "file" then acc + n.content else acc) 0 tree
