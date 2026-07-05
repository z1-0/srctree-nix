{ lib }:
(lib.load { src = ../__fixtures/empty; }).tree.children
