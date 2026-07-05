{ lib }:
let tree = (lib.load { src = ../__fixtures/deep; }).tree; in
builtins.length tree.children
