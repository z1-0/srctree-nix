{ super }:

# leaves :: Node -> [Node]
#
# Collect all leaf nodes (type == "file") into a flat list.
# Implemented via fold; dir nodes are excluded from the result.
#
# Example:
#   get all file names
#     map (f: f.name) (alg.leaves tree)
#   count leaf nodes
#     builtins.length (alg.leaves tree)

super.fold (acc: node: if node.type == "file" then acc ++ [ node ] else acc) [ ]
