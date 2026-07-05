{ lib, haumeaLib }:
let
  tree = (lib.load { src = ../__fixtures__/common; loader = haumeaLib.loaders.path; }).tree;
  fileTypes = builtins.all (c: c.type == "file") tree.children;
  names = builtins.sort builtins.lessThan (map (c: c.name) tree.children);
in
{
  childCount = builtins.length tree.children;
  fileTypes = fileTypes;
  names = names;
}
