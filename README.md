# srctree-nix

A Nix library for filesystem-based tree structures with functional algorithms.

## Quick start

### Add to your flake

Add `srctree` to your flake inputs:

```nix
inputs = {
  srctree.url = "github:z1-0/srctree-nix";
};
```

### Example

Say you keep one Nix file per host in `./hosts`, each exposing `{ enable, system, ... }`. Load the tree, keep only the hosts that opted in, wrap each survivor in `nixosSystem`, and expose them as `nixosConfigurations`:

```nix
{ srctree, nixpkgs }:

let
  lib = srctree.lib;

  # 1. Load the tree: ./hosts/foo.nix becomes a file Node
  hosts = lib.load ./hosts;

  # 2. Filter leaves: drop hosts with enable = false; dirs survive if any child does
  enabled = lib.alg.filterLeaves (node:
    node.content.enable or false
  ) hosts;

  # 3. Map leaves: turn each remaining host config into a NixOS system
  systems = lib.alg.mapLeaves (node:
    node // {
      content = nixpkgs.lib.nixosSystem {
        system = node.content.system;
        modules = [ node.content ];
      };
    }
  ) enabled;

  # 4. View the tree as an attribute set: systems.<hostname>.<attr>
  nixosConfigurations = lib.toAttrs systems;
in
  nixosConfigurations
```

---

## Data structure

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

Symlinks are followed: a symlink whose name ends in `.nix` is loaded as a file node; any other symlink becomes a dir node whose children `readDir` resolves. A symlink to a plain file, or a dangling one, fails in `readDir` when the dir node's children are forced (e.g. by `leaves`, `flatten`, or `toAttrs`). You get the error instead of a node that silently disappears.

> [!WARNING]
> Symlinks are followed with no cycle detection. A link that points back into its own ancestry (e.g. `ln -s . self`) recurses until the evaluator errors on stack depth, rather than terminating; keep symlinked directories pointing outside the tree or into a sibling subtree.

```nix
lib.load :: Path -> Node | null
```

### `lib.toAttrs`

`toAttrs` makes the tree read like a filesystem, [haumea](https://github.com/nix-community/haumea)-style: each dir node also indexes its children, so the file at `x/y/z.nix` shows up as `attrs.x.y.z`, holding the Node itself. The tree itself doesn't change: `name`, `type`, `path`, and `children` stay, and every `lib.alg` function keeps working on the result. The one gotcha: the index is a snapshot of the tree at the moment `toAttrs` ran, so if you transform the tree afterwards, `children` updates but the index stays stale. Transform the tree first, then `toAttrs` last.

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
#   children = [ ... ];           # canonical, unchanged
#   foo = { ... };                # child dir, indexed by path segment
#   bar = <Node>;                 # child file node, indexed by path segment
# }
```

> [!WARNING]
> `name`, `type`, `path`, `children`, and `content` are reserved: a child with one of those names makes the colliding attribute a lazy error that fires only when touched, reminding you to rename the child.

---

## Tree algorithms (`lib.alg`)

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

Prune the tree by predicate. The predicate is tested against every node: a failed file is dropped; a failed dir is pruned, subtree included. Returns `null` if the root does not survive.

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

---

## Related Projects

- [haumea](https://github.com/nix-community/haumea): a filesystem-based module system for Nix.
- [metatree](https://github.com/z1-0/metatree-nix): builds on srctree, adding `_meta` metadata extracted from each `.nix` file's AST and stripped before evaluation.
