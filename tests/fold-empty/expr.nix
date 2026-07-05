{ lib }:
lib.alg.fold (acc: n: acc) 0 (lib.load { src = ../__fixtures__/empty; }).tree
