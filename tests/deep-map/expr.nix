{ lib }:
let
  tree = (lib.load { src = ../__fixtures/deep; }).tree;
  addPrefix = node:
    if node.type == "file" then node // { content = "mapped-${node.content}"; }
    else node;
  mapped = lib.alg.map addPrefix tree;
in
lib.fromTree mapped