{ lib }:
(lib.load { src = ../__fixture; }).type == "dir"
