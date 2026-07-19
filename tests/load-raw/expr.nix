{ lib }:
let
  tree = lib.load { src = ../__fixtures/common; };
in
{
  name = tree.name;
  type = tree.type;
  childCount = builtins.length tree.children;
}
