{ lib }:
let
  tree = lib.load { src = ../__fixture; };
  child = builtins.head tree.children;
in
child.name == "hello"
