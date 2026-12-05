src:

let
  inherit (builtins)
    attrNames
    concatMap
    filter
    head
    match
    pathExists
    readDir
    ;

  inherit (import ./util.nix) checkChildren;

  go =
    dir:
    let
      dirContents = readDir dir;
    in
    # Checking here keeps `load` lazy: this level is validated when its
    # `children` is evaluated, not when the root is.
    checkChildren (toString dir) (
      concatMap (mkNode dir dirContents) (
        filter (name: match "\\..*" name == null) (attrNames dirContents)
      )
    );

  mkNode =
    dir: dirContents: childName:
    let
      childDir = dir + "/${childName}";
      childType = dirContents.${childName};
      nixMatch = match "(.+)\\.nix" childName;
      isNix = (childType == "regular" || childType == "symlink") && nixMatch != null;
      isDir = childType == "directory";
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

  tree =
    if !pathExists src then
      null
    else if !pathExists (toString src + "/.") then
      throw "srctree failed to load '${toString src}': not a directory"
    else
      {
        name = baseNameOf src;
        path = src;
        type = "dir";
        children = go src;
      };
in
tree
