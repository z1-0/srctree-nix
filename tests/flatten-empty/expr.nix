{ lib }:
let
  result = lib.alg.flatten (lib.load { src = ../__fixtures__/empty; });
in
builtins.length result == 1
&& (builtins.elemAt result 0).name == "empty"
&& (builtins.elemAt result 0).type == "dir"
&& (builtins.elemAt result 0).children == [ ]
