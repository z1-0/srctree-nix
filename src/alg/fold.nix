{ self }:

# fold :: (a -> Node -> a) -> a -> Node -> a
#
# Depth-first catamorphism over a tree. Internal (dir) nodes are processed
# after all children have been folded into the accumulator.
#
# Parameters:
#   op   : a -> Node -> a   Binary operator: accumulator -> node -> accumulator
#   init : a                 Identity element for the fold
#   tree : Node              Root of the tree to fold
# Returns: a
#
# Example:
#   count all file nodes
#     alg.fold (acc: node: acc + (if node.type == "file" then 1 else 0)) 0 tree
#
#   sum the size field of all files
#     alg.fold (acc: node: acc + (if node.type == "file" then node.size else 0)) 0 tree

op: init: tree:

if tree.type == "file" then
  op init tree

else
  op (builtins.foldl' (acc: node: self op acc node) init tree.children) tree
