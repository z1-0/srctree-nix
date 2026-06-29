{ lib }:
let tree = lib.load { src = ../__fixtures__/deep; }; in
builtins.length tree.children == 1
