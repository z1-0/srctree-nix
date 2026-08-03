/**
  Filter a tree by predicate.

  - File nodes: pass through if pred holds; null otherwise.
  - Dir nodes: pass through if pred holds, with null children stripped;
    the whole subtree is null if the dir itself fails pred.

  # Type

  ```
  filter :: (Node -> Bool) -> Node -> Node | null
  ```

  # Arguments

  - [pred] (Node -> Bool) Predicate to test each node against
  - [node] (Node) Root node

  # Examples

  ```nix
  # keep only .nix files and directories
  alg.filter (n: n.type == "dir" || builtins.match ".*\\.nix" n.name != null) tree

  # keep nodes whose name starts with "test"
  alg.filter (n: builtins.match "test.*" n.name != null) tree
  ```
*/

let
  filter = pred: node:

  if node.type == "file" then
    if pred node then node else null

  else if pred node then
    node // {
      children = builtins.concatMap (c:
        let
          res = filter pred c;
        in
        if res == null then [ ] else [ res ]
      ) node.children;
    }

  else
    null;
in

filter
