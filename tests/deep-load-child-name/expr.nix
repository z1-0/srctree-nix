{ lib }:
let tree = (lib.load { src = ../__fixtures__/deep; }).tree; in
(builtins.elemAt tree.children 0).name
