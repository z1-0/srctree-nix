{ lib }:
(lib.loadHaumea { src = ../__fixtures/deep; }).tree.type
