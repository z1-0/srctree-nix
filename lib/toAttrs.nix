/**
  Makes the tree read like a filesystem, haumea-style: each dir node
  also indexes its children, so the file at `x/y/z.nix` shows up as
  `attrs.x.y.z`, holding the Node itself. The tree itself doesn't
  change: `name`, `type`, `path`, and `children` stay, and every tree
  algorithm keeps working on the result. The one gotcha: the index is a
  snapshot of the tree at the moment `toAttrs` ran, so if you still
  transform the tree afterwards, `children` updates but the index stays
  stale. Transform the tree first, then `toAttrs` last.

  The names `name`, `type`, `path`, `children`, and `content` are reserved:
  a child with one of those names makes the colliding attribute a lazy
  error that fires only when touched, so rename the child.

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
in

node:

assert node != null;

alg.traverse (n: n) (
  n:
  # This rebuilds only `children`; the indexed attributes below stay the
  # same, so transforming an Attrs leaves them stale (see the doc comment
  # above).
  n
  // builtins.listToAttrs (
    map (c: {
      name = c.name;
      value =
        if builtins.elem c.name reserved then
          throw ''
            srctree: child '${c.name}' at '${n.path}' clashes with the
            reserved attribute '${c.name}'; rename the child or access it
            via the directory's children
          ''
        else
          c;
    }) n.children
  )
) node
