{ self }:

op: init: tree:

if tree.type == "file" then
  op init tree

else
  op (builtins.foldl' (acc: node: self op acc node) init tree.children) tree
