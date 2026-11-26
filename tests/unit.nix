{
  lib,
}:
let
  alg = lib.alg;
  inherit (builtins) attrNames length tryEval;

  check =
    name: expected: result:
    if expected == result then [ ] else [ { inherit name expected result; } ];

  expectFailure =
    name: expr:
    if (tryEval expr).success then
      [
        {
          inherit name;
          expected = "evaluation failure";
          result = "evaluated successfully";
        }
      ]
    else
      [ ];

  mkFile = name: content: {
    type = "file";
    inherit name content;
    path = "/virtual/${name}.nix";
  };

  mkDir = name: children: {
    type = "dir";
    inherit name children;
    path = "/virtual/${name}";
  };

  tree = mkDir "root" [
    (mkFile "a" 1)
    (mkFile "b" 2)
    (mkDir "sub" [
      (mkFile "c" 3)
      (mkDir "empty" [ ])
    ])
  ];

  names = map (n: n.name);
in
(check "all: every file node is positive" true (
  alg.all (n: n.type != "file" || n.content > 0) tree
))
++ (check "all: not every file node is >= 2 (a=1 fails)" false (
  alg.all (n: n.type != "file" || n.content >= 2) tree
))
++ (check "all: empty dir passes an always-true predicate" true (
  alg.all (n: true) (mkDir "only" [ ])
))
++ (check "any: a file with content 3 exists" true (
  alg.any (n: n.type == "file" && n.content == 3) tree
))
++ (check "any: no file with content 99" false (
  alg.any (n: n.type == "file" && n.content == 99) tree
))
++ (check "filter: keep dirs plus the \"b\" file" [ "b" "empty" "sub" "root" ] (
  names (alg.flatten (alg.filter (n: n.type == "dir" || n.name == "b") tree))
))
++ (check "filter: pruning the root yields null" true (
  alg.filter (n: n.name == "c" || (n.type == "dir" && n.name == "sub")) tree == null
))
++ (check "filter: keeps a pruned dir (children all dropped)" [ "b" "empty" "sub" "root" ] (
  names (alg.flatten (alg.filter (n: n.type == "dir" || n.name == "b") tree))
))
++ (check "filterLeaves: keep content > 1, dirs auto-kept" [ "b" "c" "sub" "root" ] (
  names (alg.flatten (alg.filterLeaves (n: n.content > 1) tree))
))
++ (check "filterLeaves: nothing survives yields null" true (
  alg.filterLeaves (n: n.content > 99) tree == null
))
++ (check "filterLeaves: keep every file" [ "a" "b" "c" "sub" "root" ] (
  names (alg.flatten (alg.filterLeaves (n: true) tree))
))
++ (check "find: finds the c file" "c" (
  (alg.find (n: n.type == "file" && n.content == 3) tree).name
))
++ (check "find: no match yields null" true (
  alg.find (n: n.type == "file" && n.content == 99) tree == null
))
++ (check "find: first file in pre-order is a" "a" ((alg.find (n: n.type == "file") tree).name))
++ (check "flatten: counts 6 nodes" 6 (length (alg.flatten tree)))
++ (check "flatten: post-order" [ "a" "b" "c" "empty" "sub" "root" ] (names (alg.flatten tree)))
++ (check "fold: counts 3 file nodes" 3 (
  alg.fold (acc: n: acc + (if n.type == "file" then 1 else 0)) 0 tree
))
++ (check "fold: collecting names equals flatten" [ "a" "b" "c" "empty" "sub" "root" ] (
  alg.fold (acc: n: acc ++ [ n.name ]) [ ] tree
))
++ (check "leaves: only file nodes" [ "a" "b" "c" ] (names (alg.leaves tree)))
++ (check "map: every node renamed, dirs included" [ "a!" "b!" "c!" "empty!" "sub!" "root!" ] (
  names (alg.flatten (alg.map (n: n // { name = n.name + "!"; }) tree))
))
++ (check "map: file contents map to findable nodes" 30 (
  (alg.find (n: n.name == "c") (
    alg.map (n: if n.type == "file" then n // { content = n.content * 10; } else n) tree
  )).content
))
++ (check "mapLeaves: transforms only file nodes" 30 (
  (alg.find (n: n.name == "c") (alg.mapLeaves (n: n // { content = n.content * 10; }) tree)).content
))
++ (check "mapLeaves: dirs pass through untouched" [ "a" "b" "c" "empty" "sub" "root" ] (
  names (alg.flatten (alg.mapLeaves (n: n) tree))
))
++ (check "traverse: onDir sees transformed dir" "dir" (
  (alg.traverse (n: n) (n: n // { kind = "dir"; }) tree).kind
))
++ (check "toAttrs: keeps canonical fields" "root" (lib.toAttrs tree).name)
++ (check "toAttrs: children are preserved as-is" 3 (length (lib.toAttrs tree).children))
++ (check "toAttrs: file is indexed by its path segment" 2 (lib.toAttrs tree).b.content)
++ (check "toAttrs: deep indexing x.y.z" 3 (lib.toAttrs tree).sub.c.content)
++ (check "toAttrs: leaf list correct through the view" [ "a" "b" "c" ] (
  names (alg.leaves (lib.toAttrs tree))
))
++ (check "toAttrs: empty dir has only canonical fields" [ "children" "name" "path" "type" ] (
  attrNames (lib.toAttrs (mkDir "e" [ ]))
))
++ (expectFailure "toAttrs: null input asserts" (lib.toAttrs null))
++ (expectFailure "toAttrs: reserved child name is a lazy error" (
  (lib.toAttrs (mkDir "r" [ (mkFile "name" 1) ])).name
))
++ (expectFailure "toAttrs: duplicate sibling names are a lazy error" (
  (lib.toAttrs (
    mkDir "dup" [
      (mkFile "a" 1)
      (mkFile "a" 2)
    ]
  )).a
))
++ (check "toAttrs: other keys resolve when a sibling is duplicated" 3 (
  (lib.toAttrs (
    mkDir "dup" [
      (mkFile "a" 1)
      (mkFile "a" 2)
      (mkFile "b" 3)
    ]
  )).b.content
))
++ (check "toAttrs: duplicate keys still show up once in attrNames"
  [
    "a"
    "children"
    "name"
    "path"
    "type"
  ]
  (
    attrNames (
      lib.toAttrs (
        mkDir "dup" [
          (mkFile "a" 1)
          (mkFile "a" 2)
        ]
      )
    )
  )
)
++ (check "toAttrs: duplicates stay visible in children" 2 (
  length
    (lib.toAttrs (
      mkDir "dup" [
        (mkFile "a" 1)
        (mkFile "a" 2)
      ]
    )).children
))
