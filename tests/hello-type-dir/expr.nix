{ lib }:
(lib.load { src = ../__fixture; }).tree.type
