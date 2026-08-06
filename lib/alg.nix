let
  /**
    True if pred holds for every node.

    Short-circuits: stops as soon as pred fails for a node.

    # Type

    ```
    all :: (Node -> Bool) -> Node -> Bool
    ```

    # Arguments

    - [pred] (Node -> Bool) Predicate tested against each node
    - [node] (Node) Root node

    # Examples

    ```nix
    # are all file contents positive?
    alg.all (n: n.type != "file" || n.content > 0) tree

    # are all file contents strings?
    alg.all (n: n.type != "file" || builtins.isString n.content) tree
    ```
  */
  all =
    pred:
    let
      go =
        node:
        if node.type == "file" then
          pred node
        else
          pred node && builtins.all go node.children;
    in
    go;

  /**
    True if pred holds for at least one node.

    Short-circuits: stops as soon as pred holds for a node.

    # Type

    ```
    any :: (Node -> Bool) -> Node -> Bool
    ```

    # Arguments

    - [pred] (Node -> Bool) Predicate tested against each node
    - [node] (Node) Root node

    # Examples

    ```nix
    # does any file contain a negative value?
    alg.any (n: n.type == "file" && n.content < 0) tree

    # is there any file named "config.nix"?
    alg.any (n: n.type == "file" && n.name == "config.nix") tree
    ```
  */
  any =
    pred:
    let
      go =
        node:
        if node.type == "file" then
          pred node
        else
          pred node || builtins.any go node.children;
    in
    go;

  /**
    Filter a tree with separate callbacks for file and dir nodes.

    onFile maps a file node to a survivor (or null). onDir receives a dir
    node whose surviving children are already filtered, and decides whether
    the dir itself survives.
  */
  filterWith =
    onFile: onDir:
    traverse onFile (
      n:
      let
        children = builtins.filter (c: c != null) n.children;
      in
      if onDir n children then n // { children = children; } else null
    );

  /**
    Filter a tree by predicate.

    The predicate is tested against every node. A file node is kept iff it
    passes; a dir node is kept iff it passes, with non-surviving children
    stripped, and is pruned entirely (subtree included) otherwise. The whole
    tree is null if the root does not survive.

    See also `filterLeaves` for a version that only tests file nodes and
    keeps dirs automatically.

    # Type

    ```
    filter :: (Node -> Bool) -> Node -> Node | null
    ```

    # Arguments

    - [pred] (Node -> Bool) Predicate tested against each node
    - [node] (Node) Root node

    # Examples

    ```nix
    # keep nodes whose name starts with "test", pruning failed subtrees
    alg.filter (n: builtins.match "test.*" n.name != null) tree

    # keep every file and every dir except "sub"
    alg.filter (n: n.type == "file" || n.name != "sub") tree
    ```
  */
  filter =
    pred:
    filterWith (n: if pred n then n else null) (n: _: pred n);

  /**
    Filter a tree by predicate, testing file nodes only.

    A dir node survives iff at least one of its children survives, no
    predicate is ever applied to it.

    # Type

    ```
    filterLeaves :: (Node -> Bool) -> Node -> Node | null
    ```

    # Arguments

    - [pred] (Node -> Bool) Predicate tested against each file node
    - [node] (Node) Root node

    # Examples

    ```nix
    # keep only files whose content is greater than 1, dirs auto-kept
    alg.filterLeaves (n: n.content > 1) tree

    # keep only files whose name starts with "test"
    alg.filterLeaves (n: builtins.match "test.*" n.name != null) tree
    ```
  */
  filterLeaves =
    pred:
    filterWith (n: if pred n then n else null) (_: children: children != [ ]);

  /**
    Depth-first search for the first node matching pred, in pre-order.

    Returns the matching node, or null if nothing matches.

    # Type

    ```
    find :: (Node -> Bool) -> Node -> Node | null
    ```

    # Arguments

    - [pred] (Node -> Bool) Predicate tested against each node
    - [node] (Node) Root node

    # Examples

    ```nix
    # find the first file whose content is 42
    alg.find (n: n.type == "file" && n.content == 42) tree

    # find the first dir whose name is "services"
    alg.find (n: n.type == "dir" && n.name == "services") tree
    ```
  */
  find =
    pred:
    let
      go =
        node:
        if pred node then
          node
        else if node.type == "file" then
          null
        else
          builtins.foldl' (acc: child: if acc != null then acc else go child) null node.children;
    in
    go;

  /**
    Flatten the tree into a flat list, depth first (post-order).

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
  fold =
    op: init: tree:
    if tree.type == "file" then
      op init tree
    else
      op (builtins.foldl' (acc: node: fold op acc node) init tree.children) tree;

  /**
    Collect all file nodes into a flat list, depth first (post-order).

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
    Bottom-up functorial map over the tree (post-order).

    Transforms children first, then applies f to the parent.

    # Type

    ```
    map :: (Node -> Node) -> Node -> Node
    ```

    # Arguments

    - [f] (Node -> Node) Function applied to each node, bottom-up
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
    Map a function over the file nodes only; dirs pass through untouched.

    # Type

    ```
    mapLeaves :: (Node -> Node) -> Node -> Node
    ```

    # Arguments

    - [f] (Node -> Node) Function applied to each file node
    - [node] (Node) Root node (including subtree)

    # Examples

    ```nix
    # uppercase the content of every file node
    alg.mapLeaves (n: n // { content = builtins.toUpper n.content; }) tree

    # multiply the content of every file node by 10
    alg.mapLeaves (n: n // { content = n.content * 10; }) tree
    ```
  */
  mapLeaves = f: traverse f (n: n);

  /**
    Generic bottom-up depth-first traversal.

    onFile receives a file node as-is.
    onDir receives a dir node whose children are already transformed.

    # Type

    ```
    traverse :: (Node -> a) -> (Node -> a) -> Node -> a
    ```
  */
  traverse =
    onFile: onDir:
    let
      go =
        node:
        if node.type == "file" then
          onFile node
        else
          onDir (node // { children = builtins.map go node.children; });
    in
    go;
in

{
  inherit
    all
    any
    filter
    filterLeaves
    find
    flatten
    fold
    leaves
    map
    mapLeaves
    traverse
    ;
}
