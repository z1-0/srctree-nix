/**
  Top-down functorial map over the tree.

  Transforms children first, then applies f to the parent.

  # Type

  ```
  map :: (Node -> Node) -> Node -> Node
  ```

  # Arguments

  - [f] (Node -> Node) Function applied to each node
  - [node] (Node) Root node (including subtree)

  # Examples

  ```nix
  # annotate every node with metadata
  alg.map (n: n // { meta = { created = "2025-01-01"; }; }) tree

  # uppercase the content of file nodes
  alg.map (n: if n.type == "file" then n // { content = builtins.toUpper n.content; } else n) tree
  ```
*/

let
  mapTree = f: node:

  if node.type == "file" then
    f node

  else
    f (node // { children = map (mapTree f) node.children; });
in

mapTree
