{ lib }:
let tree = (lib.loadHaumea { src = ../__fixtures/deep; }).tree; in
builtins.length tree.children
