{ super }:

super.fold (acc: node: if node.type == "file" then acc ++ [ node ] else acc) [ ]
