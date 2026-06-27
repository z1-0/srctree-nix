{ ... }:

{ onLeaf, onBranch }:

let
  go = node: if node.type == "file" then onLeaf node else onBranch node (map go node.children);
in
go
