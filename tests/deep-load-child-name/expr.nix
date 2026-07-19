{ lib }:
let tree = (lib.loadHaumea { src = ../__fixtures/deep; }).tree; in
(builtins.elemAt tree.children 0).name
