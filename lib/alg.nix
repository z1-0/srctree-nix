let
  /**
    Generic depth-first traversal.

    onDir receives a dir node whose children are already transformed.

    # Type

    ```
    traverse :: (Node -> a) -> (Node -> a) -> Node -> a
    ```
  */
  traverse = onFile: onDir: let
    go = node:
      if node.type == "file" then onFile node
      else onDir (node // { children = builtins.map go node.children; });
  in go;

  /**
    Depth-first catamorphism over a tree.

    Processes each dir node after folding its children into the accumulator.

    # Type

    ```
    fold :: (a -> Node -> a) -> a -> Node -> a
    ```

    # Arguments

    - [op] (a -> Node -> a) Binary operator: accumulator -> node -> accumulator
    - [init] (a) Identity element for the fold
    - [tree] (Node) Root of the tree to fold

    # Examples

    ```nix
    # count all file nodes
    alg.fold (acc: node: acc + (if node.type == "file" then 1 else 0)) 0 tree

    # sum the size field of all files
    alg.fold (acc: node: acc + (if node.type == "file" then node.size else 0)) 0 tree
    ```
  */
  fold = op: init: tree:
    if tree.type == "file" then op init tree
    else op (builtins.foldl' (acc: node: fold op acc node) init tree.children) tree;

  /**
    Top-down functorial map over the tree.

    Transforms children first, then applies f to the parent.

    # Type

    ```
    map :: (Node -> Node) -> Node -> Node
    ```

    # Arguments

    - [f] (Node -> Node) Function applied to each node
    - [node] (Node) Root node (including subtree)

    # Examples

    ```nix
    # annotate every node with metadata
    alg.map (n: n // { meta = { created = "2025-01-01"; }; }) tree

    # uppercase the content of file nodes
    alg.map (n: if n.type == "file" then n // { content = builtins.toUpper n.content; } else n) tree
    ```
  */
  map = f: traverse f f;

  /**
    Filter a tree by predicate.

    - File nodes: pass through if pred holds; null otherwise.
    - Dir nodes: pass through if pred holds, with null children stripped;
      the whole subtree is null if the dir itself fails pred.

    # Type

    ```
    filter :: (Node -> Bool) -> Node -> Node | null
    ```

    # Arguments

    - [pred] (Node -> Bool) Predicate to test each node against
    - [node] (Node) Root node

    # Examples

    ```nix
    # keep only .nix files and directories
    alg.filter (n: n.type == "dir" || builtins.match ".*\\.nix" n.name != null) tree

    # keep nodes whose name starts with "test"
    alg.filter (n: builtins.match "test.*" n.name != null) tree
    ```
  */
  filter = pred: traverse
    (n: if pred n then n else null)
    (n: if pred n then n // { children = builtins.filter (c: c != null) n.children; } else null);

  /**
    Collect all leaf nodes (type == "file") into a flat list.

    Drops dir nodes from the result.

    # Type

    ```
    leaves :: Node -> [Node]
    ```

    # Examples

    ```nix
    # get all file names
    map (f: f.name) (alg.leaves tree)

    # count leaf nodes
    builtins.length (alg.leaves tree)
    ```
  */
  leaves = fold (acc: n: if n.type == "file" then acc ++ [ n ] else acc) [ ];

  /**
    Flatten the tree into a flat list, depth first.

    Unlike leaves, this includes all nodes (both dir and file).

    # Type

    ```
    flatten :: Node -> [Node]
    ```

    # Examples

    ```nix
    # collect all paths
    map (n: n.path) (alg.flatten tree)

    # collect all node names
    map (n: n.name) (alg.flatten tree)
    ```
  */
  flatten = fold (acc: n: acc ++ [ n ]) [ ];
in

{
  inherit filter flatten fold leaves map;
}
