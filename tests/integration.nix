{
  lib,
}:
let
  alg = lib.alg;
  inherit (builtins)
    hasAttr
    head
    length
    tryEval
    ;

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

  tree = lib.load ./fixture;
  names = map (n: n.name);

  pipeline = lib.toAttrs (
    alg.map (n: if n.type == "file" then n // { content = n.content * 10; } else n) (
      alg.filterLeaves (n: n.content > 1) tree
    )
  );
in
(check "load: root node is a dir" "dir" tree.type)
++ (check "load: root name comes from the directory" "fixture" tree.name)
++ (check "load: 4 entries (symlinks and hidden entries are skipped)" 4 (length tree.children))
++ (check "load: entry names" [ "a" "b" "link" "nested" ] (names tree.children))
++ (check "load: hidden file is skipped" null (alg.find (n: n.name == ".hidden") tree))
++ (check "load: hidden dir is skipped" null (alg.find (n: n.name == ".hidden-dir") tree))
++ (check "load: hidden dir subtree is skipped" null (alg.find (n: n.name == "x") tree))
++ (check "load: regular .nix file is a file node" 1 ((alg.find (n: n.name == "a") tree).content))
++ (check "load: .nix symlink follows its target" 1 (
  (alg.find (n: n.type == "file" && n.name == "link") tree).content
))
++ (check "load: symlink to a dir is skipped" null (alg.find (n: n.name == "dirlink") tree))
++ (check "load: symlink to a plain file is skipped" null (alg.find (n: n.name == "filelink") tree))
++ (check "load: dangling symlink is skipped" null (alg.find (n: n.name == "dangling") tree))
++ (check "load: nested directory content" 3 (
  (head (alg.find (n: n.name == "nested") tree).children).content
))
++ (expectFailure "load: a file as root throws (not a directory)" (lib.load ./fixture/a.nix))
++ (check "load: reading the root does not check the whole tree" "dir"
  (lib.load ./nested-conflict-fixture).type
)
++ (expectFailure "load: a dir/file name clash is rejected" (
  length (lib.load ./conflict-fixture).children
))
++ (expectFailure "load: a nested clash is rejected" (
  length (head (lib.load ./nested-conflict-fixture).children).children
))
++ (expectFailure "toAttrs: a duplicate-name clash is still a lazy error" (
  (lib.toAttrs {
    name = "dup";
    type = "dir";
    path = "/virtual/dup";
    children = [
      {
        name = "abc";
        type = "file";
        path = "/virtual/dup/abc.nix";
        content = 1;
      }
      {
        name = "abc";
        type = "dir";
        path = "/virtual/dup/abc";
        children = [ ];
      }
    ];
  }).abc.name
))
++ (check "load: missing path yields null" true (lib.load ./does-not-exist == null))
++ (check "pipeline: filterLeaves > map > toAttrs on b" 20 pipeline.b.content)
++ (check "pipeline: nested c is 30" 30 pipeline.nested.c.content)
++ (check "pipeline: a is filtered out" false (hasAttr "a" pipeline))
++ (check "pipeline: link.nix is filtered out" false (hasAttr "link" pipeline))
