{ lib }:
(lib.load { src = ../__fixtures__/deep; }).type == "dir"
