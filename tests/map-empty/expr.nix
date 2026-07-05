{ lib }:
let tree = (lib.load { src = ../__fixtures/empty; }).tree; in
lib.toAttrs (lib.alg.map (n: n) tree)
