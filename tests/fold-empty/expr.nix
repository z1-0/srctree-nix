{ lib }:
lib.alg.fold (acc: n: acc) 0 (lib.loadHaumea { src = ../__fixtures/empty; }).tree
