{ lib }:
builtins.tryEval (lib.alg.map (x: x) null)
