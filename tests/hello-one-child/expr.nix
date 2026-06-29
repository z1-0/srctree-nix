{ lib }:
let tree = lib.load { src = ../__fixture; }; in
builtins.length tree.children == 1
