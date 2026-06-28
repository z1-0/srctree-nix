{ lib }:
let
  result = builtins.tryEval (lib.traverse (node: node) { name = "bad"; });
in
if result.success then false else builtins.substring 0 37 result.value == "traverse: expected Node with 'type' field"
