{ lib }:
lib.alg.leaves (lib.load { src = ../__fixtures/empty; }).tree
