let
  reserved = [
    "name"
    "type"
    "path"
    "children"
    "content"
  ];

  entry = node: "${if node.type == "dir" then "directory" else "file"} '${toString node.path}'";

  # Group `children` by `name`. Lazy `throw` on a reserved or duplicated name.
  indexChildren =
    reserved: parentPath: children:
    builtins.mapAttrs (
      name: nodes:
      if builtins.elem name reserved then
        throw ''
          srctree failed to index '${parentPath}': child '${name}' uses a reserved
          attribute name; rename the child or read the node from the `children` list
        ''
      else if builtins.length nodes > 1 then
        throw ''
          srctree failed to index '${parentPath}': more than one child is named '${name}'
          - ${entry (builtins.head nodes)}
          - ${entry (builtins.elemAt nodes 1)}
        ''
      else
        builtins.head nodes
    ) (builtins.groupBy (c: c.name) children);

  # Force checks one level deep, without evaluating `content`.
  forceIndex =
    index: builtins.foldl' (acc: name: builtins.seq index.${name} acc) null (builtins.attrNames index);

  /**
    Check one level of siblings, then return `children` unchanged.

    The check runs the first time the list is evaluated, so a clash deeper
    in the tree only throws once something walks down to it. Node contents
    are never forced.
  */
  checkChildren =
    parentPath: children: builtins.seq (forceIndex (indexChildren [ ] parentPath children)) children;
in
{
  inherit reserved indexChildren checkChildren;
}
