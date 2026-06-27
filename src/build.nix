{ lib, haumea }:

{
  src,
  loader ? haumea.lib.loaders.default,
  inputs ? { },
  transformer ? [ ],
}:

let
  inherit (builtins) readDir attrValues mapAttrs;

  values = haumea.lib.load {
    inherit
      src
      loader
      inputs
      transformer
      ;
  };

  build =
    dir: vals:
    let
      entries = readDir dir;
      process =
        name: type:
        if type == "regular" then
          let
            attrName = builtins.head (builtins.match "(.*)\\.nix$" name);
          in
          if vals ? ${attrName} then
            {
              name = attrName;
              path = dir + "/${name}";
              type = "file";
              content = vals.${attrName};
            }
          else
            null
        else if type == "directory" then
          if vals ? ${name} && builtins.isAttrs vals.${name} then
            build (dir + "/${name}") vals.${name}
          else
            null
        else
          null;
    in
    {
      name = builtins.baseNameOf dir;
      path = dir;
      type = "dir";
      children = builtins.filter (e: e != null) (attrValues (mapAttrs process entries));
    };
in
build src values
