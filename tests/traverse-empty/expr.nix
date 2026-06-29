{ lib }:
lib.alg.traverse (n: if n.type == "file" then 1 else 0) (lib.load { src = ../__fixtures__/empty; })
