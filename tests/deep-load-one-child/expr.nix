{ lib }:
let tree = (lib.load { src = ../__fixtures__/deep; }).tree; in
builtins.length tree.children
