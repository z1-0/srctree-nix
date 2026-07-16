{ lib }:
let
  addOne = node: if node.type == "file" then node // { content = node.content + 1; } else node;

  tree = (lib.load { src = ../__fixtures/common; }).tree;
  mapped = lib.alg.map addOne tree;
in
lib.fromTree mapped
