_:

{
  src,
  attrs,
}:

let
  inherit (builtins)
    attrNames
    attrValues
    head
    match
    readDir
    ;

  go =
    dir: nodeAttrs:
    let
      entries = readDir dir;
      safeNodeAttrs = if builtins.isAttrs nodeAttrs then nodeAttrs else { };
    in
    builtins.listToAttrs (
      builtins.concatMap (
        name:
        let
          entryType = entries.${name};
          path = dir + "/${name}";
          m = match "(.*)\\.nix" name;
        in
        if entryType == "directory" then
          [
            {
              name = name;
              value = {
                inherit name path;
                type = "dir";
                children = attrValues (go path (safeNodeAttrs.${name} or { }));
              };
            }
          ]
        else if m != null then
          let
            nodeName = head m;
          in
          [
            {
              name = nodeName;
              value = {
                name = nodeName;
                inherit path;
                type = "file";
                content = safeNodeAttrs.${nodeName} or null;
              };
            }
          ]
        else
          [ ]
      ) (attrNames entries)
    );

  tree = go src attrs;
in

{
  name = baseNameOf src;
  path = src;
  type = "dir";
  children = attrValues tree;
}
