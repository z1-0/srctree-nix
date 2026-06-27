{ lib, haumea }:

{ src
, loader ? haumea.loaders.default
, inputs ? {}
, transformer ? []
}:

let
  inherit (builtins)
    readDir attrValues mapAttrs isFunction filter head match substring stringLength;

  matchers =
    if isFunction loader then
      [ (haumea.matchers.nix loader) ]
    else
      loader;

  stripVisibility = name:
    let m = match "^_+([^_].*)$" name;
    in if m == null then name else head m;

  stripExtension = name:
    let m = match "(.*)\\.nix$" name;
    in head m;

  build = dir: let
    entries = readDir dir;

    process = name: type:
      if type == "regular" then
        let
          stripped = stripVisibility name;
          m = filter (m: m.matches stripped) matchers;
        in
          if m == [] then null
          else {
            name = stripExtension stripped;
            path = dir + "/${name}";
            type = "file";
            content = lib.fix (self:
              (head m).loader
                (inputs // { inherit self; super = {}; root = {}; })
                (dir + "/${name}"));
          }
      else if type == "directory" then
        build (dir + "/${name}")
      else null;

  in {
    name = builtins.baseNameOf dir;
    path = dir;
    type = "dir";
    children = builtins.filter (e: e != null)
      (attrValues (mapAttrs process entries));
  };
in
  build src
