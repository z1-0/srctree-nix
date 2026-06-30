{ lib }:
builtins.tryEval (lib.alg.filter (n: true) null)
