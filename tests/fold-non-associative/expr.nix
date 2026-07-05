{ lib }:
let
  tree = (lib.load { src = ../__fixtures/common; }).tree;
  result = lib.alg.fold (acc: n: if n.type == "file" then acc ++ [ n.content ] else acc) [] tree;
in
result