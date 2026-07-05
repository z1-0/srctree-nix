{ lib }:
(lib.load { src = ../__fixtures__/deep; }).tree.type
