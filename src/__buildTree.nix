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
  inherit (builtins) attrNames head match pathExists readDir;

  go = dir: segments:
    let
      dirEntries = readDir dir;
    in
      builtins.filter (n: n != null) (map (mkNode dir segments dirEntries) (attrNames dirEntries));

  mkNode = dir: segments: dirEntries: entryName: let
    entryDir = dir + "/${entryName}";
    entrySegments = segments ++ [entryName];
    entryType = dirEntries.${entryName};
    isDir = entryType == "directory" || (entryType == "symlink" && pathExists (entryDir + "/."));
    nixMatch = match "(.+)\\.nix" entryName;
    isNix = (entryType == "regular" || entryType == "symlink") && nixMatch != null;
  in
    if isDir then {
      path = entryDir;
      name = entryName;
      type = "dir";
      children = go entryDir entrySegments;
    }
    else if isNix then let
      nodeName = head nixMatch;
    in {
      path = entryDir;
      name = nodeName;
      type = "file";
      content = getContent segments nodeName;
    }
    else null;
in

if !pathExists src then null else {
  name = baseNameOf src;
  path = src;
  type = "dir";
  children = go src [];
}
