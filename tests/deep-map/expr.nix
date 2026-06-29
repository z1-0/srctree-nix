{ lib }:
let
  tree = lib.load { src = ../__fixtures__/deep; };
  addPrefix = node:
    if node.type == "file" then node // { content = "mapped-${node.content}"; }
    else node;
  mapped = lib.map addPrefix tree;
in
lib.toAttrset mapped