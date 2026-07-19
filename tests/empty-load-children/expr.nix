{ lib }:
(lib.loadHaumea { src = ../__fixtures/empty; }).tree.children
