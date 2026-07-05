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
    readDir
    stringLength
    substring
    ;

  hasSuffix =
    suffix: content:
    let
      lenSuffix = stringLength suffix;
      lenContent = stringLength content;
    in
    lenContent >= lenSuffix && substring (lenContent - lenSuffix) lenContent content == suffix;

  go =
    dir: nodeAttrs:
    let
      entries = readDir dir;
    in
    foldl' (
      acc: name:
      let
        type = entries.${name};
        path = dir + "/${name}";
        nodeName = if hasSuffix ".nix" name then substring 0 (stringLength name - 4) name else name;
      in
      if type == "directory" then
        if hasSuffix ".nix" name then
          abort "Directory with .nix extension: ${name}"
        else
          let
            children = go path (nodeAttrs.${nodeName} or { });
          in
          acc
          // {
            ${nodeName} = {
              name = nodeName;
              path = toString path;
              type = "dir";
              children = attrValues children;
            };
          }
      else if hasSuffix ".nix" name then
        acc
        // {
          ${nodeName} = {
            name = nodeName;
            path = toString path;
            type = "file";
            content = nodeAttrs.${nodeName} or null;
          };
        }
      else
        acc
    ) { } (attrNames entries);

  tree = go src attrs;
in

{
  name = baseNameOf src;
  path = toString src;
  type = "dir";
  children = attrValues tree;
}
