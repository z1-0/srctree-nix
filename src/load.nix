{ haumea }:

{
  src,
  loader ? haumea.lib.loaders.default,
  inputs ? { },
  transformer ? [ ],
}:

let
  inherit (builtins)
    attrValues
    concatStringsSep
    elemAt
    head
    length
    mapAttrs
    match
    ;

  lastOf = xs: elemAt xs (length xs - 1);

  treeLoader =
    loaderInputs: path:
    let
      name = head (match ".*/([^/]+)\\.nix$" (toString path));
      actualValue = loader loaderInputs path;
    in
    {
      inherit name;
      path = toString path;
      type = "file";
      content = actualValue;
    };

  treeTransformer =
    cursor: value:
    let
      dirPath = if cursor == [ ] then src else src + "/${concatStringsSep "/" cursor}";
      dirName = if cursor == [ ] then baseNameOf src else lastOf cursor;
      children = attrValues (mapAttrs (_: child: child) value);
    in
    {
      name = dirName;
      path = dirPath;
      type = "dir";
      inherit children;
    };
in

haumea.lib.load {
  inherit src inputs;
  loader = treeLoader;
  transformer = transformer ++ [ treeTransformer ];
}
