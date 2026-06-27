{ lib }:

let
  tree = lib.build { src = ./__fixture; };
  child = builtins.head tree.children;
in
tree.type == "dir"
&& child.name == "hello"
&& child.type == "file"
&& child.content == 42
