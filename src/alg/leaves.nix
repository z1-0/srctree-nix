{ super }:

super.traverse (node: if node.type == "file" then [ node ] else builtins.concatLists node.children)
