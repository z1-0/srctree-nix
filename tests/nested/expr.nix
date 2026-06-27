{ lib }:

lib.toAttrset (lib.build { src = ./__fixture; })
