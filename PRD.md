# Haumea Tree Traversal — PRD

## Problem Statement

Haumea maps a filesystem directory tree into a Nix attribute set, discarding filesystem metadata (path, entry type) in the process. Users who need to traverse, query, or transform the directory structure—rather than consuming the final attrset—have no abstraction available. Every cross-cutting concern (collecting private files, building a path index, transforming multiple nodes by name pattern) requires manually reimplementing haumea's internal scanning and recursion.

## Solution

A traversal library on top of haumea's filesystem-based module system that exposes a **Decorated Tree**: each node is an explicit Node with `path`, `type`, and either `content` (file) or `children` (dir). The library provides a generic catamorphism (`traverse`) as the recursion skeleton, and four high-level operations (`map`, `filter`, `fold`, `flatten`) built on top of it.

Users pass the same `{ src, matchers, inputs, transformer }` as haumea's `load`, but get back a Decorated Tree instead of a bare attrset. A `toAttrset` function collapses the tree back to haumea-compatible output for backward compatibility.

## User Stories

1. As a library author, I want to collect all files with `__` visibility into a list, so that I can audit which modules are internal-only.
2. As a library author, I want to find all files matching a name pattern across a deep directory tree, so that I can apply bulk operations without manually walking the tree.
3. As a library author, I want to transform every file node's content (e.g. wrap each loaded value), so that I can inject cross-cutting metadata without modifying each source file.
4. As a library author, I want to filter out hidden files and directories from the tree, so that the public-facing API only exposes intended modules.
5. As a library author, I want to fold over the tree to build a path-to-content index, so that I can generate documentation or dependency graphs.
6. As a library author, I want to flatten the tree into a flat list of nodes, so that I can apply standard Nix list operations (filter, map, sort) on the complete set of entries.
7. As a library author, I want to access each node's filesystem path alongside its loaded content, so that I can make decisions based on file location rather than attribute position.
8. As a library author, I want to use a generic `traverse` (catamorphism) to define custom tree operations not covered by the four built-ins, so that I am not limited to a fixed set of traversals.
9. As a library author, I want to call `toAttrset` on a Decorated Tree to get a haumea-compatible pure attrset, so that I can use the traversal library without breaking existing consumers.

## Implementation Decisions

### Module Structure

- `build.nix` — entry point. Scans a filesystem directory (`src`), loads files via haumea-compatible matchers/loaders, and produces a Decorated Tree (root Node).
- `traverse.nix` — catamorphism. Implements `{ onLeaf, onBranch } → Tree → b`. The only recursive skeleton. All other operations delegate to it.
- `map.nix`, `filter.nix`, `fold.nix`, `flatten.nix` — each a trivial caller of `traverse` with the appropriate callbacks.
- `toAttrset.nix` — collapses a Decorated Tree into a plain attrset, matching haumea's output shape.

### Tree Construction

Build a Decorated Tree from the same `{ src, matchers, inputs, transformer }` arguments as haumea's `load`. The construction follows the same two-phase process haumea uses internally:

1. Scan the directory with `builtins.readDir` → `aggregate` phase, building a node tree with `path`, `type`, `visibility`
2. Apply visibility filtering (public/hidden/private rules)
3. Load files via matchers, applying `fix` at file level
4. Expose the resulting Node tree (before collapsing to flat attrset)

### API Contracts

```
build : { src: Path, matchers?: [Matcher], inputs?: AttrSet, transformer?: [Transformer] } → Node
```

Node shape:
- Leaf: `{ name: String, path: Path, type = "file", content: Any }`
- Branch: `{ name: String, path: Path, type = "dir", children: [Node] }`

### Dependency on Haumea

Haumea is a flake input. The library reuses haumea's `loaders`, `matchers`, and `transformers` modules, but reimplements the scanning and view logic (~90 lines from haumea's `load.nix`) to expose the internal node tree. This avoids invasively modifying haumea while maintaining full signature and output compatibility.

### Catamorphism (traverse) Design

`traverse` is a postorder catamorphism — children are processed before the parent. This lets `onBranch` receive already-folded child results, enabling correct `fold` and compositional `map`/`filter`.

## Testing Decisions

### What makes a good test

- Test observable behavior (Node structure, operation results), not internal recursion details.
- Each operation (`map`, `filter`, `fold`, `flatten`) is tested independently with known input trees.
- `traverse` is tested by verifying that `map`, `filter`, `fold`, and `flatten` produce correct results (indirect verification).
- Edge cases: empty directory, single file, deeply nested directory, mixed visibility files.

### Test fixtures

Small checked-in directory trees under `tests/fixtures/`:

```
tests/fixtures/
├── simple/          — one file
├── nested/          — nested dirs with files at each level
├── visibility/      — mix of public/hidden/private
└── empty-dir/       — directory with no files
```

Each test case builds a Decorated Tree from a fixture, applies operations, and asserts the output matches expectations via Nix evaluation.

### Test infrastructure

Haumea provides `loadEvalTests` for writing declarative evaluation tests. This library follows the same pattern: a `tests/default.nix` that loads fixtures, builds trees, runs operations, and asserts results with `builtins.assert` or `builtins.abort`.

## Out of Scope

- **No new loader types** — reuse haumea's loaders and matchers directly.
- **No transformer enhancements** — haumea's transformer API is unchanged; the Decorated Tree does not replace transformers.
- **No mutation or effect tracking** — Nix is pure; all operations are pure transformations.
- **No cycle detection** — haumea's `fix` handles self-references; the traversal does not add cycle handling beyond what haumea provides.
- **No serialisation** — no import/export of Decorated Trees to JSON or other formats.

## Further Notes

The project name (directory) is "heamua-tree". It should be a standalone Nix flake with haumea as a flake input, following the same structure as haumea's own repository (src/, tests/, flake.nix).
