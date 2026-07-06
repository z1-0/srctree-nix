{ super }:

# flatten :: Node -> [Node]
#
# Flatten the entire subtree into a single-level list via depth-first traversal.
# Unlike leaves, this includes all nodes (both dir and file).
#
# Example:
#   collect all paths
#     map (n: n.path) (alg.flatten tree)
#
#   collect all node names
#     map (n: n.name) (alg.flatten tree)

super.fold (acc: node: acc ++ [ node ]) [ ]
