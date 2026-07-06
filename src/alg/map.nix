{ self }:

# map :: (Node -> Node) -> Node -> Node
#
# Top-down functorial map over the tree. Children are transformed first,
# then the current node is mapped via f. Tree structure is preserved.
#
# Parameters:
#   f    : Node -> Node      Morphism applied to every node
#   node : Node              Root node (including subtree)
# Returns: Node (newly constructed)
#
# Example: annotate every node with metadata
#   alg.map (n: n // { meta = { created = "2025-01-01"; }; }) tree
# Example: uppercase the content of file nodes
#   alg.map (n: if n.type == "file" then n // { content = builtins.toUpper n.content; } else n) tree

f:

node:

if node.type == "file" then
  f node

else
  f (node // { children = map (self f) node.children; })
