_:

{
  src,
  /*
  getContent :: [String] -> String -> a
    paths: directory path as a list of names (e.g. ["level1" "level2"])
    name: file name without .nix extension
    returns: file content
  */
  getContent,
}:

let
  inherit (builtins)
    attrNames
    head
    match
    readDir
    ;

  go =
    dir: paths:
    let
      entries = readDir dir;
    in
    builtins.concatMap (
      entry:
      let
        entryDir = dir + "/${entry}";
        entryPaths = paths ++ [ entry ];
        entryType = entries.${entry};
        nixMatch = match "(.*)\\.nix" entry;
        isDir = entryType == "directory" || (entryType == "symlink" && builtins.pathExists (entryDir + "/."));
        isNix = (entryType == "regular" || entryType == "symlink") && nixMatch != null;
      in
      if isDir then
        [
          {
            path = entryDir;
            name = entry;
            type = "dir";
            children = go entryDir entryPaths;
          }
        ]
      else if isNix then
        let
          nodeName = head nixMatch;
        in
        [
          {
            path = entryDir;
            name = nodeName;
            type = "file";
            content = getContent paths nodeName;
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
  children = go src [ ];
}
