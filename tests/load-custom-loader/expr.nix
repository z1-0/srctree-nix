{ lib }:
lib.fromTree (lib.load {
  src = ../__fixtures/common;
  loader = inputs: path: { wrapped = 42; };
}).tree
