{ self }:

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

node:

if node.type == "file" then
  [ node ]

else
  builtins.concatMap self node.children
