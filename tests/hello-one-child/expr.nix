{ lib }:
let tree = (lib.loadHaumea { src = ../__fixture; }).tree; in
builtins.length tree.children
