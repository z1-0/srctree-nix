# haumea-tree

Builds a tree on [Haumea](https://github.com/nix-community/haumea)'s filesystem-to-attribute mapping. You can transform the tree with functional algorithms, then convert it back to a regular Nix attribute set.

## Motivation

In multiple projects, I've implemented a lot of "magic" using Haumea's custom Loaders and Transformers. But when I tried to abstract and reuse this magic, I found myself forced to write a lot of recursive code by hand, and was constantly constrained by the low-level rules of Loaders and Transformers.

The [Red-Green Tree](https://ericlippert.com/2012/06/08/red-green-trees/) concept in syntax trees gave me an idea:

- Red Tree — what Haumea gives you. A filesystem layout mapped to attributes, Loader and Transformer rules and all.
- Green Tree — atop the Red Tree, with real tree structure, traversal, composition. You work here.

Compose, traverse, modify nodes. Leave Loaders and Transformers alone. Lower the Green Tree back to Red when you are done. Build finishes.

In short, play in the green, shit in the red.

---

## Quick start

### 1. Add to your flake

Add `haumea-tree` to your flake inputs:

```nix
inputs.haumea-tree.url = "github:z1-0/haumea-tree";
```

### 2. Pipeline example

Load a directory, keep only file nodes whose value is greater than 1, multiply the remaining values by 10, and convert back to a regular attribute set:

```nix
{ haumea-tree }:

let
  lib = haumea-tree.lib;

  # 1. Load directory and build tree
  result = lib.load {
    src = ./config-dir;
  };

  # 2. Filter: keep directories; for files, content must be > 1
  filteredTree = lib.alg.filter (node:
    node.type != "file" || node.content > 1
  ) result.tree;

  # 3. Map: multiply all file node values by 10
  mappedTree = lib.alg.map (node:
    if node.type == "file"
    then node // { content = node.content * 10; }
    else node
  ) filteredTree;

  # 4. Convert back to attribute set
  finalAttrs = lib.fromTree mappedTree;
in
  finalAttrs
```

---

## Data structure: Node

Every directory and `.nix` file is a **Node** with one of two shapes:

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

`lib.load` wraps `haumea.lib.load`, same arguments and defaults. Returns `{ attrs, tree }`.

- **Type signature**:

  ```nix
  lib.load :: { src :: Path, loader :: Loader?, inputs :: Attrs?, transformer :: [Transformer]? } -> { attrs :: Attrs, tree :: Node }
  ```

- `attrs`: haumea's output.
- `tree`: root Node.

---

### `lib.toTree`

Combine a directory path with haumea's attrs into a Node tree. This is what `lib.load` calls internally. Use it directly if you already ran haumea yourself.

- **Type signature**:

  ```nix
  lib.toTree :: { src :: Path, attrs :: Attrs } -> Node
  ```

- `src`: source path.
- `attrs`: evaluated attrset (e.g. from `haumea.lib.load`).

Returns the root Node.

---

### `lib.fromTree`

Fold a Node tree (or subtree) back into a nested attrset.

- **Type signature**:

  ```nix
  lib.fromTree :: Node -> Attrs
  ```

- **Note**:
  > [!WARNING]
  > Throws `fromTree: expected Node, got null` if `node` is null. Make sure the root of your filtered tree is not null before converting.

---

## Tree algorithms (`lib.alg`)

All tree operations live under `lib.alg`.

### `lib.alg.filter`

Prune the tree by predicate.

- **Type signature**:

  ```nix
  lib.alg.filter :: (Node -> Bool) -> Node -> (Node | null)
  ```

- **Example** (keep only nodes whose name starts with `"service"`):

  ```nix
  lib.alg.filter (node:
    builtins.match "service.*" node.name != null
  ) tree
  ```

---

### `lib.alg.map`

Transform every node top-down. Tree structure stays intact.

- **Type signature**:

  ```nix
  lib.alg.map :: (Node -> Node) -> Node -> Node
  ```

- **Example** (uppercase all file node content, assuming string content):

  ```nix
  lib.alg.map (node:
    if node.type == "file"
    then node // { content = builtins.toUpper node.content; }
    else node
  ) tree
  ```

---

### `lib.alg.fold`

Depth-first fold (catamorphism). Good for aggregating metadata or counting.

- **Type signature**:

  ```nix
  lib.alg.fold :: (acc -> Node -> acc) -> acc -> Node -> acc
  ```

- **Example 1** (count all file nodes in the tree):

  ```nix
  lib.alg.fold (acc: node:
    acc + (if node.type == "file" then 1 else 0)
  ) 0 tree
  ```

- **Example 2** (collect all node paths into a list):

  ```nix
  lib.alg.fold (acc: node:
    acc ++ [ node.path ]
  ) [ ] tree
  ```

---

### `lib.alg.leaves`

Flat list of file nodes only.

- **Type signature**:

  ```nix
  lib.alg.leaves :: Node -> [Node]
  ```

- **Example** (list names of all Nix files):

  ```nix
  map (fileNode: fileNode.name) (lib.alg.leaves tree)
  ```

---

### `lib.alg.flatten`

Flat list of all nodes (files and directories) via depth-first traversal.

- **Type signature**:

  ```nix
  lib.alg.flatten :: Node -> [Node]
  ```

- **Example** (collect all paths):

  ```nix
  map (node: node.path) (lib.alg.flatten tree)
  ```
