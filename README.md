# srctree

A Nix library for filesystem-based tree structures with functional algorithms.

## Motivation

I'm a big fan of [Haumea](https://github.com/nix-community/haumea). Most of my projects use it, and I've built a lot of "magic" with its Loaders and Transformers. But when I tried to abstract and reuse this magic, I found myself writing recursive code by hand, constrained by the internal rules of Loaders and Transformers. So this library was born.

srctree starts from the same insight — a directory of Nix files is a tree — and makes the tree itself the product: load it with `lib.load`, transform it with `lib.alg`, and when you're done, view it as a plain attribute set with `lib.toAttrs`. Build finishes.

---

## Quick start

### Add to your flake

Add `srctree` to your flake inputs:

```nix
inputs = {
  srctree.url = "github:z1-0/srctree-nix";
};
```

### Pipeline example

Load a directory, keep only file nodes whose value is greater than 1, multiply the remaining values by 10, and convert back to a regular attribute set:

```nix
{ srctree }:

let
  lib = srctree.lib;

  # 1. Load directory and build tree
  tree = lib.load ./config-dir;

  # 2. Filter: keep only files whose content is > 1; dirs survive if any child does
  filteredTree = lib.alg.filterLeaves (node:
    node.content > 1
  ) tree;

  # 3. Map: multiply all file node values by 10
  mappedTree = lib.alg.map (node:
    if node.type == "file"
    then node // { content = node.content * 10; }
    else node
  ) filteredTree;

  # 4. Convert to an attribute-set view
  finalAttrs = lib.toAttrs mappedTree;
in
  finalAttrs
```

---

## Data structure: Node

Every directory and `.nix` file is a Node with one of two shapes:

### Directory node

```nix
{
  name = "dirname";
  type = "dir";
  path = /absolute/path/dir;
  children = [ ... ];          # child nodes
}
```

### File node

Only `.nix` files. Others get skipped, same as haumea's default loader.

```nix
{
  name = "filename";
  type = "file";
  path = /absolute/path/f.nix;
  content = ...;               # evaluated result
}
```

---

## Core API

### `lib.load`

Load a directory of `.nix` files using `import` directly. Returns a root Node, or `null` if the directory does not exist; throws if the path exists but is not a directory.

Symlinks are followed: a symlink whose name ends in `.nix` is loaded as a file node; any other symlink becomes a dir node whose children `readDir` resolves. A symlink to a plain file, or a dangling one, fails in `readDir` when the dir node's children are forced (e.g. by `leaves`, `flatten`, or `toAttrs`) — it surfaces as an error instead of vanishing silently.

> [!WARNING]
> Symlinks are followed with no cycle detection. A link that points back into its own ancestry (e.g. `ln -s . self`) recurses forever and hangs the evaluation; keep symlinked directories pointing outside the tree or into a sibling subtree.

```nix
lib.load :: Path -> Node | null
```

### `lib.toAttrs`

Convert a tree into an attribute-set view: every dir node keeps its canonical fields and also serves as a filesystem-based index of its children, so a file at `x/y/z.nix` is reached as `attrs.x.y.z`, and that value is the Node itself.

```nix
lib.toAttrs :: Node -> Attrs
```

Example:

```nix
lib.toAttrs (lib.load ./config-dir)
# {
#   name = "config-dir";
#   type = "dir";
#   path = /absolute/path/config-dir;
#   children = [ ... ];   # canonical, unchanged
#   foo = { ... };        # child dir, indexed by path segment
#   bar = <Node>;         # child file node, indexed by path segment
# }
```

> [!WARNING]
> - Asserts if `node` is null. Check the result of `load`/`filterLeaves` first.
> - `name`, `type`, `path`, `children`, `content` are reserved: a child with one of those names makes the colliding attribute a lazy error that fires only when touched, reminding you to rename the child.
> - The result is a view, not a tree: the indexed attributes mirror the children as they were when `toAttrs` ran. Running a tree algorithm on an Attrs rebuilds `children` but leaves them stale. Transform the tree first, then `toAttrs` last; never transform the result.

---

## Tree algorithms (`lib.alg`)

All tree operations live under `lib.alg`.

### `lib.alg.all` / `lib.alg.any`

Test whether a predicate holds for every / at least one node.

```nix
lib.alg.all :: (Node -> Bool) -> Node -> Bool
lib.alg.any :: (Node -> Bool) -> Node -> Bool
```

Example (are all file contents positive?):

```nix
lib.alg.all (node: node.type != "file" || node.content > 0) tree
```

Example (is there any file with negative content?):

```nix
lib.alg.any (node: node.type == "file" && node.content < 0) tree
```

### `lib.alg.filter`

Prune the tree by predicate. The predicate is tested against every node: a failed file is dropped; a failed dir is pruned entirely, subtree included. Returns `null` if the root does not survive.

```nix
lib.alg.filter :: (Node -> Bool) -> Node -> (Node | null)
```

Example (keep every node except the dir named `"sub"`):

```nix
lib.alg.filter (node:
  node.type == "file" || node.name != "sub"
) tree
```

### `lib.alg.filterLeaves`

Prune the tree by predicate, testing file nodes only. Dirs are kept automatically as long as at least one child survives.

```nix
lib.alg.filterLeaves :: (Node -> Bool) -> Node -> (Node | null)
```

Example (keep only files whose content is greater than 1):

```nix
lib.alg.filterLeaves (node:
  node.content > 1
) tree
```

### `lib.alg.find`

Depth-first search for the first matching node (pre-order).

```nix
lib.alg.find :: (Node -> Bool) -> Node -> (Node | null)
```

Example (find the first file whose content is 42):

```nix
lib.alg.find (node: node.type == "file" && node.content == 42) tree
```

### `lib.alg.flatten`

Flat list of all nodes (files and directories) via depth-first traversal (post-order).

```nix
lib.alg.flatten :: Node -> [Node]
```

Example (collect all paths):

```nix
map (node: node.path) (lib.alg.flatten tree)
```

### `lib.alg.fold`

Depth-first fold (catamorphism). Good for aggregating metadata or counting.

```nix
lib.alg.fold :: (acc -> Node -> acc) -> acc -> Node -> acc
```

Example 1 (count all file nodes in the tree):

```nix
lib.alg.fold (acc: node:
  acc + (if node.type == "file" then 1 else 0)
) 0 tree
```

Example 2 (collect all node paths into a list):

```nix
lib.alg.fold (acc: node:
  acc ++ [ node.path ]
) [ ] tree
```

### `lib.alg.leaves`

Flat list of file nodes only, depth first (post-order).

```nix
lib.alg.leaves :: Node -> [Node]
```

Example (list names of all Nix files):

```nix
map (fileNode: fileNode.name) (lib.alg.leaves tree)
```

### `lib.alg.map`

Transform every node bottom-up (children first, then the parent). Tree structure stays intact.

```nix
lib.alg.map :: (Node -> Node) -> Node -> Node
```

Example (uppercase all file node content, assuming string content):

```nix
lib.alg.map (node:
  if node.type == "file"
  then node // { content = builtins.toUpper node.content; }
  else node
) tree
```

### `lib.alg.mapLeaves`

Map a function over the file nodes only; dirs pass through untouched.

```nix
lib.alg.mapLeaves :: (Node -> Node) -> Node -> Node
```

Example (uppercase all file node content, assuming string content):

```nix
lib.alg.mapLeaves (node:
  node // { content = builtins.toUpper node.content; }
) tree
```

### `lib.alg.traverse`

Low-level bottom-up traversal primitive used to build the combinators above. Receives one callback for file nodes and one for dir nodes (whose children are already transformed).

```nix
lib.alg.traverse :: (Node -> a) -> (Node -> a) -> Node -> a
```

Example (uppercase all file node content, dirs unchanged):

```nix
lib.alg.traverse
  (node: node // { content = builtins.toUpper node.content; })
  (node: node)
  tree
```
