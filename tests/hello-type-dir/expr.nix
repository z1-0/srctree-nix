{ lib }:
(lib.loadHaumea { src = ../__fixture; }).tree.type
