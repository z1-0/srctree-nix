src:

let
  inherit (builtins) attrNames concatMap head match pathExists readDir;

  go = dir:
    let
      dirEntries = readDir dir;
    in
    concatMap (mkNode dir dirEntries) (attrNames dirEntries);

  mkNode = dir: dirEntries: entryName:
    let
      entryDir = dir + "/${entryName}";
      entryType = dirEntries.${entryName};
      nixMatch = match "(.+)\\.nix" entryName;
      isNix = (entryType == "regular" || entryType == "symlink") && nixMatch != null;
    in
    if entryType == "directory" then [
      {
        path = entryDir;
        name = entryName;
        type = "dir";
        children = go entryDir;
      }
    ]
    else if isNix then [
      {
        path = entryDir;
        name = head nixMatch;
        type = "file";
        content = import entryDir;
      }
    ]
    else [ ];
in

if !pathExists src then null else {
  name = baseNameOf src;
  path = src;
  type = "dir";
  children = go src;
}
