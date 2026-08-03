/**
  Collect all leaf nodes (type == "file") into a flat list.

  Drops dir nodes from the result.

  # Type

  ```
  leaves :: Node -> [Node]
  ```

  # Examples

  ```nix
  # get all file names
  map (f: f.name) (alg.leaves tree)

  # count leaf nodes
  builtins.length (alg.leaves tree)
  ```
*/

let
  leaves = node:

  if node.type == "file" then
    [ node ]

  else
    builtins.concatMap leaves node.children;
in

leaves
