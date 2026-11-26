/**
  Makes the tree read like a filesystem, haumea-style: each dir node also
  indexes its children, so the file at `x/y/z.nix` shows up as
  `attrs.x.y.z` and holds the Node itself. The tree does not change:
  `name`, `type`, `path`, and `children` stay, and the tree algorithms
  keep working on the result.

  The index is a snapshot taken when `toAttrs` runs. Changing the tree
  afterwards updates `children` but leaves the indexed attributes stale,
  so transform the tree first and call `toAttrs` last.

  `name`, `type`, `path`, `children`, and `content` are reserved. A child
  with one of those names turns that attribute into a lazy error, which
  fires only when the attribute is read; rename the child or read the node
  from the `children` list. Sibling nodes with the same `name` make that
  attribute a lazy error too, since the index is keyed by name. `children`
  still holds both.

  Asserts that `node` is not null.

  # Type

  ```
  toAttrs :: Node -> Attrs
  ```

  # Arguments

  - [node] (Node) Root node (including subtree)

  # Examples

  ```nix
  toAttrs (load ./config-dir)
  ```
*/
let
  alg = import ./alg.nix;
  reserved = [
    "name"
    "type"
    "path"
    "children"
    "content"
  ];
  entry = c: "${if c.type == "dir" then "directory" else "file"} '${toString c.path}'";
in

node:

assert node != null;

alg.traverse (n: n) (
  n:
  # `n` already carries the transformed children; the index is built once
  # below, so a later transform updates `children` but not the index.
  n
  // builtins.mapAttrs (
    name: nodes:
    if builtins.elem name reserved then
      throw ''
        srctree failed to index '${toString n.path}': child '${name}' uses a reserved
        attribute name; rename the child or read the node from the `children` list
      ''
    else if builtins.length nodes > 1 then
      throw ''
        srctree failed to index '${toString n.path}': more than one child is named '${name}'
        - ${entry (builtins.head nodes)}
        - ${entry (builtins.elemAt nodes 1)}
      ''
    else
      builtins.head nodes
  ) (builtins.groupBy (c: c.name) n.children)
) node
