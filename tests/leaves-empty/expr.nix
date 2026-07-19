{ lib }:
lib.alg.leaves (lib.loadHaumea { src = ../__fixtures/empty; }).tree
