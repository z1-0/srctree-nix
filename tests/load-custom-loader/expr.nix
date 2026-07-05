{ lib }:
lib.toAttrs (lib.load {
  src = ../__fixtures__/common;
  loader = inputs: path: { wrapped = 42; };
}).tree
