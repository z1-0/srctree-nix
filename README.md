# srctree

A Nix library for filesystem-based tree structures with functional algorithms.

## Motivation

I'm a big fan of [Haumea](https://github.com/nix-community/haumea). Most of my projects use it, and I've built a lot of "magic" with its Loaders and Transformers. But when I tried to abstract and reuse this magic, I found myself writing recursive code by hand, constrained by the internal rules of Loaders and Transformers. So this library was born.

The [Red-Green Tree](https://ericlippert.com/2012/06/08/red-green-trees/) concept inspired the Haumea integration:

- Red Tree: what Haumea gives you. A filesystem layout mapped to attributes, Loader and Transformer rules included.
- Green Tree: built on top of the Red Tree, with real tree structure, traversal, and composition. This is where you work.

Compose, traverse, modify nodes. Leave Loaders and Transformers alone. When you're done, lower the Green Tree back to Red. Build finishes.

In short: play in the green, shit in the red.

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

  # 4. Convert back to attribute set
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

Load a directory of `.nix` files using `import` directly. Returns a root Node, or `null` if the directory does not exist.

```nix
lib.load :: Path -> Node | null
```

### `lib.toAttrs`

Convert a tree (or subtree) into Haumea's filesystem-to-attribute mapping.

```nix
lib.toAttrs :: Node -> Attrs
```

> [!WARNING]
> Throws if `node` is null. Make sure the root of your filtered tree is not null before converting.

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
lib.alg.all (node: node.type == "file" -> node.content > 0) tree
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
