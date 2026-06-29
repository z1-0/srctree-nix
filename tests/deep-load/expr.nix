{ lib }:
let
  tree = lib.load { src = ../__fixtures__/deep; };
in
tree.type == "dir"
&& builtins.length tree.children == 1
&& (builtins.elemAt tree.children 0).type == "dir"
&& (builtins.elemAt tree.children 0).name == "level1"