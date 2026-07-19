{ lib, haumeaLib }:
let
  tree = (lib.loadHaumea { src = ../__fixtures/common; loader = haumeaLib.loaders.callPackage; }).tree;
in
{
  childCount = builtins.length tree.children;
  dirType = tree.type;
  childNames = builtins.sort builtins.lessThan (map (c: c.name) tree.children);
  childTypes = builtins.all (c: c.type == "file") tree.children;
}
