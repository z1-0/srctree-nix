{ lib }:
builtins.tryEval (lib.alg.fold (acc: n: acc) 0 null)
