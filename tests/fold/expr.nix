{ lib }:

let
  tree = lib.build { src = ./__fixture; };
in
lib.fold (acc: n:
  if n.type == "file" then acc + n.content else acc
) 0 tree
