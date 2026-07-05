{ lib }:
let
  tree = (lib.load { src = ../__fixtures__/common; }).tree;
  mapped = lib.alg.map (n: if n.type == "file" then n // { content = n.content + 1; } else n) tree;
  mappedAgain = lib.alg.map (n: if n.type == "file" then n // { content = n.content * 2; } else n) mapped;
in
lib.toAttrs mappedAgain
