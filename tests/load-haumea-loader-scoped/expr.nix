{ lib, haumeaLib }:
lib.toAttrs (lib.load {
  src = ../__fixtures/common;
  loader = haumeaLib.loaders.scoped;
}).tree
