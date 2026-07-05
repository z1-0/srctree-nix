{ lib, haumeaLib }:
lib.toAttrs (lib.load {
  src = ../__fixtures__/common;
  loader = haumeaLib.loaders.scoped;
}).tree
