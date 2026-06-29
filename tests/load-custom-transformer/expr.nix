{ lib }:
lib.toAttrs (lib.load {
  src = ../__fixtures__/common;
  transformer = [
    (cursor: value: builtins.removeAttrs value ["a"])
  ];
})
