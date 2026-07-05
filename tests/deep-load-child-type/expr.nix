{ lib }:
let tree = (lib.load { src = ../__fixtures/deep; }).tree; in
(builtins.elemAt tree.children 0).type
