src:

let
  inherit (builtins)
    attrNames
    concatMap
    head
    match
    pathExists
    readDir
    ;

  go =
    dir:
    let
      dirContents = readDir dir;
    in
    concatMap (mkNode dir dirContents) (attrNames dirContents);

  mkNode =
    dir: dirContents: childName:
    let
      childDir = dir + "/${childName}";
      childType = dirContents.${childName};
      nixMatch = match "(.+)\\.nix" childName;
      isNix = (childType == "regular" || childType == "symlink") && nixMatch != null;
      isDir = childType == "directory" || childType == "symlink";
    in
    if isNix then
      [
        {
          path = childDir;
          name = head nixMatch;
          type = "file";
          content = import childDir;
        }
      ]
    else if isDir then
      [
        {
          path = childDir;
          name = childName;
          type = "dir";
          children = go childDir;
        }
      ]
    else
      [ ];
in

if !pathExists src then
  null
else if !pathExists "${src}/." then
  throw "srctree: load: '${src}' is not a directory"
else
  {
    name = baseNameOf src;
    path = src;
    type = "dir";
    children = go src;
  }
