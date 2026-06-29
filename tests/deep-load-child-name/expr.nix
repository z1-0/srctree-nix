{ lib }:
let tree = lib.load { src = ../__fixtures__/deep; }; in
(builtins.elemAt tree.children 0).name == "level1"
