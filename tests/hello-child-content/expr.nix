{ lib }:
let
  tree = (lib.loadHaumea { src = ../__fixture; }).tree;
  child = builtins.head tree.children;
in
child.content
