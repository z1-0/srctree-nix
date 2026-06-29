{ lib }:
let tree = lib.load { src = ../__fixtures__/empty; }; in
lib.toAttrs (lib.alg.map (n: n) tree)
