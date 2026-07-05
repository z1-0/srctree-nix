{ lib }:
lib.alg.leaves (lib.load { src = ../__fixtures__/empty; }).tree
