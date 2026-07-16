{ lib }:
let tree = (lib.load { src = ../__fixtures/empty; }).tree; in
lib.fromTree (lib.alg.map (n: n) tree)
