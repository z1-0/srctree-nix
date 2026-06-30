{ lib, haumeaLib }:
let
  tree = lib.load { src = ../__fixtures__/common; loader = haumeaLib.loaders.callPackage; };
in
{
  childCount = builtins.length tree.children;
  dirType = tree.type;
  childNames = builtins.sort builtins.lessThan (map (c: c.name) tree.children);
  childTypes = builtins.all (c: c.type == "file") tree.children;
}
