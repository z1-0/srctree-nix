{ super }:

super.traverse (
  node: if node.type == "file" then [ node ] else [ node ] ++ builtins.concatLists node.children
)
