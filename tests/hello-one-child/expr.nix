{ lib }:
let tree = (lib.load { src = ../__fixture; }).tree; in
builtins.length tree.children
