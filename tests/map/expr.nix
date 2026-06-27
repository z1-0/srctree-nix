{ lib }:

let
  addOne = node:
    if node.type == "file"
    then node // { content = node.content + 1; }
    else node;

  tree = lib.build { src = ../__fixtures__/common; };
  mapped = lib.map addOne tree;
in
lib.toAttrset mapped
