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
  haumea.url = "github:nix-community/haumea";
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

  # 2. Filter: keep directories; for files, content must be > 1
  filteredTree = lib.alg.filter (node:
    node.type != "file" || node.content > 1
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

### `lib.loadHaumea`

A haumea-aware loader. Same arguments and defaults as haumea. Returns `{ attrs, tree }`.

```nix
lib.loadHaumea :: { src :: Path, loader :: Loader?, inputs :: Attrs?, transformer :: [Transformer]? } -> { attrs :: Attrs, tree :: Node }
```

- `attrs`: haumea's output.
- `tree`: root Node, or `null` if `src` does not exist.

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

### `lib.alg.filter`

Prune the tree by predicate.

```nix
lib.alg.filter :: (Node -> Bool) -> Node -> (Node | null)
```

Example (keep only nodes whose name starts with `"service"`):

```nix
lib.alg.filter (node:
  builtins.match "service.*" node.name != null
) tree
```

### `lib.alg.map`

Transform every node top-down. Tree structure stays intact.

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

Flat list of file nodes only.

```nix
lib.alg.leaves :: Node -> [Node]
```

Example (list names of all Nix files):

```nix
map (fileNode: fileNode.name) (lib.alg.leaves tree)
```

### `lib.alg.flatten`

Flat list of all nodes (files and directories) via depth-first traversal.

```nix
lib.alg.flatten :: Node -> [Node]
```

Example (collect all paths):

```nix
map (node: node.path) (lib.alg.flatten tree)
```
