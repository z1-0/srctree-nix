{ lib, haumeaLib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; loader = haumeaLib.loaders.verbatim; }).tree;
  contentOf = name: (builtins.head (builtins.filter (c: c.name == name) tree.children)).content;
in
{
  childCount = builtins.length tree.children;
  dirType = tree.type;
  childNames = builtins.sort builtins.lessThan (map (c: c.name) tree.children);
  contentA = contentOf "a";
  contentB = contentOf "b";
}
