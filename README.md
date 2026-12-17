# srctree-nix

A Nix library for filesystem-based tree structures with functional algorithms.

[![License](https://img.shields.io/badge/BSD--3--Clause-blue?style=flat-square)](LICENSE)
[![Nix](https://img.shields.io/badge/Nix-flakes-5277C3?style=flat-square&logo=nixos&logoColor=white)](https://nixos.org/)

## Quick start

Add `srctree` to your flake inputs:

```nix
inputs = {
  srctree.url = "github:z1-0/srctree-nix";
};
```

There is no separate install step. Nix fetches the flake on first evaluation. The flake exposes `lib` only.

### Example

Say you keep one Nix file per host in `./hosts`, each exposing `{ enable, system, ... }`. Load the tree, keep only the hosts that opted in, wrap each remaining host in `nixosSystem`, and expose them as `nixosConfigurations`:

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
# => { <hostname> = <nixosSystem>; ... }
```

```mermaid
flowchart LR
    A[load dir] --> B[filterLeaves]
    B --> C[mapLeaves]
    C --> D[toAttrs]
```

## Why srctree

| Need                                | haumea | srctree-nix               | metatree              |
| ----------------------------------- | ------ | ------------------------- | --------------------- |
| Directory of `.nix` files as a tree | Yes    | Yes, explicit `Node` tree | Yes, built on srctree |
| Depends only on `builtins`          | No     | Yes                       | No                    |
| Functional tree algorithms          | No     | Yes, `lib.alg`            | No                    |
| Tree stays a plain value            | No     | Yes                       | No                    |
| Fixed points (`self`, `super`)      | Yes    | No                        | No                    |
| AST metadata (`_meta`) extraction   | No     | No                        | Yes                   |

srctree needs neither `pkgs` nor nixpkgs `lib`. It uses only `builtins` and `import`, so it evaluates in a plain `nix eval` with no package set and no flake input besides itself. `lib.alg` gives you `map`, `filter`, `fold`, `find` and the rest over the tree as a plain value. Shape the tree first, call `toAttrs` last. `lib.load` checks sibling name clashes lazily per directory and returns `null` for a missing path, so optional trees need no special handling.

Use [haumea](https://github.com/nix-community/haumea) for `self` / `super` fixed points, and [metatree](https://github.com/z1-0/metatree-nix) for metadata pulled from file ASTs.

## Data structure

Hidden entries (names starting with `.`) and everything inside them are skipped. Every remaining directory and `.nix` file is a Node with one of two shapes.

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

Only `.nix` files are loaded, symlinks included. Everything else is skipped.

```nix
{
  name = "filename";           # without the .nix suffix
  type = "file";
  path = /absolute/path/f.nix;
  content = ...;               # evaluated result
}
```

## API

### `lib.load`

Load a directory of `.nix` files using `import` directly. Returns a root Node, or `null` if the directory does not exist. Throws if the path exists but is not a directory.

Loading is lazy per level. Sibling name clashes are checked when a directory's `children` is evaluated, so reading the root does not walk the whole tree.

```nix
lib.load :: Path -> Node | null
```

### `lib.toAttrs`

Makes the tree read like a filesystem, [haumea](https://github.com/nix-community/haumea)-style: each dir node also indexes its children, so the file at `x/y/z.nix` shows up as `attrs.x.y.z`, holding the Node itself.

The tree itself does not change: `name`, `type`, `path`, and `children` stay, and every `lib.alg` function keeps working on the result.

```nix
lib.toAttrs :: Node -> Attrs
```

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
> `name`, `type`, `path`, `children`, and `content` are reserved. A child with one of those names makes the colliding attribute a lazy error, and it fires only when you read that attribute.

> [!WARNING]
> The index is a snapshot of the tree when `toAttrs` ran. If you transform the tree afterwards, `children` updates but the index stays stale. Transform first, call `toAttrs` last.

### Tree algorithms (`lib.alg`)

<details>
<summary><code>lib.alg.all</code> / <code>lib.alg.any</code></summary>

Test whether a predicate holds for every / at least one node. Both short-circuit.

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

</details>

<details>
<summary><code>lib.alg.filter</code></summary>

Prune the tree by predicate. The predicate is tested against every node: a failed file is dropped; a failed dir is pruned with its whole subtree. Returns `null` if the root does not survive.

```nix
lib.alg.filter :: (Node -> Bool) -> Node -> (Node | null)
```

Example (keep every node except the dir named `"sub"`):

```nix
lib.alg.filter (node:
  node.type == "file" || node.name != "sub"
) tree
```

</details>

<details>
<summary><code>lib.alg.filterLeaves</code></summary>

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

</details>

<details>
<summary><code>lib.alg.find</code></summary>

Depth-first search for the first matching node (pre-order).

```nix
lib.alg.find :: (Node -> Bool) -> Node -> (Node | null)
```

Example (find the first file whose content is 42):

```nix
lib.alg.find (node: node.type == "file" && node.content == 42) tree
```

</details>

<details>
<summary><code>lib.alg.flatten</code></summary>

Flat list of all nodes (files and directories) via depth-first traversal (post-order).

```nix
lib.alg.flatten :: Node -> [Node]
```

Example (collect all paths):

```nix
map (node: node.path) (lib.alg.flatten tree)
```

</details>

<details>
<summary><code>lib.alg.fold</code></summary>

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

</details>

<details>
<summary><code>lib.alg.leaves</code></summary>

Flat list of file nodes only, depth first (post-order).

```nix
lib.alg.leaves :: Node -> [Node]
```

Example (list names of all Nix files):

```nix
map (fileNode: fileNode.name) (lib.alg.leaves tree)
```

</details>

<details>
<summary><code>lib.alg.map</code></summary>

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

</details>

<details>
<summary><code>lib.alg.mapLeaves</code></summary>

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

</details>

<details>
<summary><code>lib.alg.traverse</code></summary>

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

</details>


## Behavior notes

- Hidden entries are skipped at every level.
- Only `.nix` files and directories are loaded. Symlinks to `.nix` files are followed; symlinks to directories, symlinks to plain files, and dangling symlinks are skipped.
- `lib.load` returns `null` for a missing path and throws for a path that exists but is not a directory.
- `lib.load` rejects sibling nodes with the same `name` (for example `foo.nix` next to a `foo/` directory) when that directory's `children` is evaluated.
- `lib.toAttrs` asserts the input is not `null`. Reserved or duplicated child names become lazy errors on the colliding attribute; other attributes still resolve.

## Limits

- Only `.nix` files are imported. Other file types are skipped, not exposed as raw paths or text.
- No `self` / `super` fixed points and no visibility rules. Hidden entries are skipped; everything else is loaded.
- No AST metadata extraction. Use [metatree](https://github.com/z1-0/metatree-nix) for that.
- No file watching. Files are imported during evaluation and Nix's own import cache applies.

## Development

Run the test suite:

```sh
nix flake check ./tests
```

Tests live in `tests/unit.nix` for the tree algorithms and `toAttrs`, and in `tests/integration.nix` for loading fixtures from disk. `tests/fixture` covers hidden entries, `.nix` symlinks, symlinks to directories and plain files, and dangling symlinks.

## Related projects

- [haumea](https://github.com/nix-community/haumea): a filesystem-based module system for Nix.
- [metatree](https://github.com/z1-0/metatree-nix): builds on srctree, adding `_meta` metadata extracted from each `.nix` file's AST and stripped before evaluation.
