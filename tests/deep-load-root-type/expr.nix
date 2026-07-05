{ lib }:
(lib.load { src = ../__fixtures/deep; }).tree.type
