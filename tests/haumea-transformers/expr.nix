{ lib, haumeaLib }:

let
  src = ../__fixtures__/common;

  # 通过 lib.load（我们的 load）测试 haumea 内置 transformer

  # liftDefault: 提取 default 属性
  testLiftDefault =
    let tree = lib.load { src = ./__fixture-lift; transformer = [ haumeaLib.transformers.liftDefault ]; };
    in tree;

  # prependUnderscore: 给非法标识符加下划线前缀
  testPrependUnderscore =
    let tree = lib.load { src = ./__fixture-underscore; transformer = [ haumeaLib.transformers.prependUnderscore ]; };
    in tree;

  # hoistAttrs: 把子节点的 config 属性提升到父级
  testHoistAttrs =
    let tree = lib.load { src = ./__fixture-hoist; transformer = [ (haumeaLib.transformers.hoistAttrs "config" "config") ]; };
    in tree;

  # hoistLists: 把子节点的 items 列表合并到父级
  testHoistLists =
    let tree = lib.load { src = ./__fixture-hoist-list; transformer = [ (haumeaLib.transformers.hoistLists "items" "allItems") ]; };
    in tree;

  # liftDefault + prependUnderscore 组合
  testCombined =
    let
      tree = lib.load {
        src = ./__fixture-lift;
        transformer = [
          haumeaLib.transformers.liftDefault
          haumeaLib.transformers.prependUnderscore
        ];
      };
    in tree;

in
{
  # liftDefault: { default = 42; } → 42
  testLiftDefault = testLiftDefault == 42;

  # prependUnderscore: "42.nix" → _42
  testPrependUnderscore = testPrependUnderscore ? _42;

  # hoistAttrs: config 从子节点提升
  testHoistAttrs = testHoistAttrs ? config;

  # hoistLists: items 合并
  testHoistLists = testHoistLists ? allItems;

  # 组合: liftDefault 先执行得到 42，prependUnderscore 再执行无影响
  testCombined = testCombined == 42;
}
