{ lib }:
let
  addOne = node: if node.type == "file" then node // { content = node.content + 1; } else node;

  tree = (lib.loadHaumea { src = ../__fixtures/common; }).tree;
  mapped = lib.alg.map addOne tree;
in
lib.toAttrs mapped
