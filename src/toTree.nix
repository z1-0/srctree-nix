_:

{
  src,
  attrs,
}:

let
  inherit (builtins)
    attrNames
    attrValues
    foldl'
    head
    match
    readDir
    ;

  mkNode =
    type: name: path: extra:
    { inherit name path type; } // extra;

  go =
    dir: nodeAttrs:
    let
      entries = readDir dir;
    in
    foldl' (
      acc: name:
      let
        entryType = entries.${name};
        path = dir + "/${name}";
        m = match "(.*)\\.nix" name;
        isNix = m != null;
        nodeName = head m;
      in
      if entryType == "directory" then
        acc
        // {
          ${name} = mkNode "dir" name path { children = attrValues (go path (nodeAttrs.${name} or { })); };
        }
      else if isNix then
        acc
        // {
          ${nodeName} = mkNode "file" nodeName path { content = nodeAttrs.${nodeName} or null; };
        }
      else
        acc
    ) { } (attrNames entries);

  tree = go src attrs;
in

{
  name = baseNameOf src;
  path = src;
  type = "dir";
  children = attrValues tree;
}
