{ lib, haumeaLib }:
lib.toAttrs (lib.loadHaumea {
  src = ../__fixtures/common;
  loader = haumeaLib.loaders.scoped;
}).tree
