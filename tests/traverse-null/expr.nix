{ lib }:
builtins.tryEval (lib.alg.traverse (x: x) null)
