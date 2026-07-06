{ self }:

# filter :: (Node -> Bool) -> Node -> Node | null
#
# Predicate-based pruning of the tree.
#   - File nodes: retained if pred holds; null otherwise.
#   - Dir nodes: retained if pred holds, with null children stripped;
#     entire subtree is nullified if the directory itself fails pred.
#
# Parameters:
#   pred : Node -> Bool      Predicate to test each node against
#   node : Node              Root node
# Returns: Node | null
#
# Example:
#   keep only .nix files and directories
#     alg.filter (n: n.type == "dir" || builtins.match ".*\\.nix" n.name != null) tree
#
#   keep nodes whose name starts with "test"
#     alg.filter (n: builtins.match "test.*" n.name != null) tree

pred: node:

if node.type == "file" then
  if pred node then node else null

else if pred node then
  node // { children = builtins.filter (c: c != null) (map (self pred) node.children); }

else
  null
