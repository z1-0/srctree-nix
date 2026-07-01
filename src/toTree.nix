_:

{
  src,
  redTree,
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

  hasPrefix = pref: str: substring 0 (stringLength pref) str == pref;

  hasSuffix =
    suf: str:
    let
      sLen = stringLength suf;
      strLen = stringLength str;
    in
    strLen >= sLen && substring (strLen - sLen) sLen str == suf;

  parseName =
    path: type:
    let
      stripped =
        if hasPrefix "_" path then
          if hasPrefix "__" path then
            substring 2 (stringLength path - 2) path
          else
            substring 1 (stringLength path - 1) path
        else
          path;
    in
    if stripped == "" || stripped == "." then
      null
    else if type == "directory" then
      stripped
    else if hasSuffix ".nix" stripped then
      substring 0 (stringLength stripped - 4) stripped
    else
      stripped;

  go =
    dir: redSubtree:
    let
      entries = readDir dir;
    in
    foldl' (
      acc: name:
      let
        type = entries.${name};
        path = dir + "/${name}";
        nodeName = parseName name type;
      in
      if nodeName == null then
        acc
      else if type == "directory" && hasSuffix ".nix" name then
        builtins.abort "Directory with .nix extension: ${name}"
      else if type != "directory" && !hasSuffix ".nix" name then
        acc
      else if type == "directory" then
        let
          children = go path (redSubtree.${nodeName} or { });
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
      else
        acc
        // {
          ${nodeName} = {
            name = nodeName;
            path = toString path;
            type = "file";
            content = redSubtree.${nodeName} or null;
          };
        }
    ) { } (attrNames entries);

  greenChildren = go src redTree;
in

{
  name = baseNameOf src;
  path = toString src;
  type = "dir";
  children = attrValues greenChildren;
}
