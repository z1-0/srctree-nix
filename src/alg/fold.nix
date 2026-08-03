/**
  Depth-first catamorphism over a tree.

  Processes each dir node after folding its children into the accumulator.

  # Type

  ```
  fold :: (a -> Node -> a) -> a -> Node -> a
  ```

  # Arguments

  - [op] (a -> Node -> a) Binary operator: accumulator -> node -> accumulator
  - [init] (a) Identity element for the fold
  - [tree] (Node) Root of the tree to fold

  # Examples

  ```nix
  # count all file nodes
  alg.fold (acc: node: acc + (if node.type == "file" then 1 else 0)) 0 tree

  # sum the size field of all files
  alg.fold (acc: node: acc + (if node.type == "file" then node.size else 0)) 0 tree
  ```
*/

let
  fold = op: init: tree:

  if tree.type == "file" then
    op init tree

  else
    op (builtins.foldl' (acc: node: fold op acc node) init tree.children) tree;
in

fold
