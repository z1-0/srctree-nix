/**
  Convert a tree into an attribute-set view (Attrs).

  Every dir node keeps its canonical fields and also serves as a
  filesystem-based index of its children: each child is reachable as an
  attribute named after its path segment, so a file at `x/y/z.nix` is
  reached as `attrs.x.y.z`.

  The names `name`, `type`, `path`, `children`, and `content` are reserved:
  a child with one of those names makes the colliding attribute a lazy
  error that fires only when touched, reminding you to rename the child.

  The result is a view, not a tree: the indexed attributes mirror the
  children as they were when `toAttrs` ran. Running a tree algorithm on
  an Attrs rebuilds `children` but leaves them stale. Transform the tree
  first, then `toAttrs` last; never transform the result.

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
  reserved = [ "name" "type" "path" "children" "content" ];
in

node:

assert node != null;

alg.traverse (n: n) (
  n:
  # Only `children` is rebuilt here; the indexed attributes below are not
  # refreshed, so transforming an Attrs leaves them stale (see the doc
  # comment above).
  n
  // builtins.listToAttrs (
    map (c: {
      name = c.name;
      value = if builtins.elem c.name reserved then
        throw ''
          srctree: child '${c.name}' at '${n.path}' clashes with the
          reserved attribute '${c.name}'; rename the child or access it
          via the directory's children
        ''
        else c;
    }) n.children
  )
) node
