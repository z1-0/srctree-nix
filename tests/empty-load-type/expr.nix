{ lib }:
(lib.load { src = ../__fixtures__/empty; }).tree.type
