{ lib }:
let tree = (lib.loadHaumea { src = ../__fixtures/empty; }).tree; in
lib.toAttrs (lib.alg.map (n: n) tree)
