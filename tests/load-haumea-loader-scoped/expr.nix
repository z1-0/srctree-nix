{ lib, haumeaLib }:
lib.fromTree (lib.load {
  src = ../__fixtures/common;
  loader = haumeaLib.loaders.scoped;
}).tree
