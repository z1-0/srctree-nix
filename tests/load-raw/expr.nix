{ lib }:
let
  tree = lib.loadRaw { src = ../__fixtures/common; };
in
{
  name = tree.name;
  type = tree.type;
  childCount = builtins.length tree.children;
}
