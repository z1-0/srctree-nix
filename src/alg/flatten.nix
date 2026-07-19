_:

/**
  Flatten the tree into a flat list, depth first.

  Unlike leaves, this includes all nodes (both dir and file).

  # Type

  ```
  flatten :: Node -> [Node]
  ```

  # Examples

  ```nix
  # collect all paths
  map (n: n.path) (alg.flatten tree)

  # collect all node names
  map (n: n.name) (alg.flatten tree)
  ```
*/

let
  go = node:
    if node.type == "file" then
      [ node ]
    else
      builtins.concatMap go node.children ++ [ node ];
in
go
