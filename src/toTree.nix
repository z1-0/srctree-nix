_:

{ src, attrs }:

let
  inherit (builtins) attrNames head match readDir;

  go =
    dir: nodeAttrs:
    let
      entries = readDir dir;
    in
    builtins.concatMap (
      entry:
      let
        entryType = entries.${entry};
        path = dir + "/${entry}";
        nixMatch = match "(.*)\\.nix" entry;
        isDir = entryType == "directory" || (entryType == "symlink" && builtins.pathExists (path + "/."));
        isNix = (entryType == "regular" || entryType == "symlink") && nixMatch != null;
      in
      if isDir then
        [
          {
            inherit path;
            name = entry;
            type = "dir";
            children = go path (nodeAttrs.${entry} or { });
          }
        ]
      else if isNix then
        let
          nodeName = head nixMatch;
        in
        [
          {
            inherit path;
            name = nodeName;
            type = "file";
            content = nodeAttrs.${nodeName} or null;
          }
        ]
      else
        [ ]
    ) (attrNames entries);
in

{
  name = baseNameOf src;
  path = src;
  type = "dir";
  children = go src (if builtins.isAttrs attrs then attrs else { });
}
