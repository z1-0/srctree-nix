{ lib }:
lib.toAttrs (lib.loadHaumea {
  src = ../__fixtures/common;
  loader = inputs: path: { wrapped = 42; };
}).tree
