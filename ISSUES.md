# Haumea-Tree 优化 Issue 列表

## Slice 1: 代码清理与预重构

**Blocked by**: None（可立即开始）
**涉及层**: 所有 `src/*.nix`、`default.nix`、所有现有测试

### What to build

清理代码中的冗余模式，为后续改动扫清障碍。移除各模块无用的 `{ ... }` 空参数，简化 `load.nix` 中的冗余 attrset 操作。所有 11 个现有测试必须通过。

### Acceptance criteria

- [ ] 移除 `filter.nix`、`fold.nix`、`flatten.nix`、`leaves.nix`、`map.nix`、`toAttrset.nix` 开头的 `{ ... }:` 空参数
- [ ] `load.nix` 中 `attrValues (mapAttrs (_: child: child) value)` 简化为 `attrValues value`
- [ ] `default.nix` 中对应的 import 调用从 `{ }` 改为无参数调用
- [ ] `nix flake check` 全部 11 个测试通过

---

## Slice 2: 修复文档与实现不一致

**Blocked by**: None
**涉及层**: `CONTEXT.md`

### What to build

将 `CONTEXT.md` 中 `traverse` 的文档签名从双回调 record 接口修正为单函数分发接口，确保文档准确反映实际实现。

### Acceptance criteria

- [ ] `CONTEXT.md` 中 `traverse` 签名从 `{ onLeaf, onBranch } → Tree → b` 改为 `alg → Tree → b`
- [ ] 说明 `alg` 通过 `node.type` 内部分发（file 节点传入原始节点，dir 节点传入 children 已处理的节点）

---

## Slice 3: traverse 输入校验

**Blocked by**: None
**涉及层**: `traverse.nix`、新增测试

### What to build

在 `traverse` 的递归函数 `go` 入口添加输入校验，确保传入的是合法 Node（具有 `type` 字段）。添加测试验证非法输入的行为。

### Acceptance criteria

- [ ] `go` 函数对缺少 `type` 字段的输入触发 `builtins.abort` 并给出明确错误信息
- [ ] 新增测试用例验证校验生效
- [ ] 现有 11 个测试不受影响

---

## Slice 4: load.nix 支持 transformer 参数

**Blocked by**: Slice 1（先清理 load.nix）
**涉及层**: `load.nix`、`default.nix`（API 表面）、新增测试

### What to build

扩展 `load` 函数签名，接受可选 `transformer` 参数。默认行为保持不变（使用内置 `treeTransformer`），用户可在内置 transformer 之前注入自定义 transformer 链。

### Acceptance criteria

- [ ] `load` 新增可选参数 `transformer ? []`
- [ ] 最终传给 `haumea.lib.load` 的 `transformer` 为 `transformer ++ [ treeTransformer ]`
- [ ] 新增测试验证自定义 transformer 在 treeTransformer 之前执行
- [ ] 现有测试不受影响（默认行为不变）

---

## Slice 5: 新增 find 和 exists 操作

**Blocked by**: None
**涉及层**: `src/find.nix`、`src/exists.nix`、`default.nix`、新增测试

### What to build

添加两个基于 `traverse` 实现的高层操作：`find` 按谓词收集所有匹配节点，`exists` 判断是否存在匹配节点。

### Acceptance criteria

- [ ] `find : (Node → Bool) → Tree → [Node]` 返回所有满足谓词的节点列表
- [ ] `exists : (Node → Bool) → Tree → Bool` 在找到第一个匹配时返回 true
- [ ] 两个函数在 `default.nix` 中导出
- [ ] 各自带至少 2 个测试用例（匹配/不匹配场景）

---

## Slice 6: 新增 size 和 depth 操作

**Blocked by**: None
**涉及层**: `src/size.nix`、`src/depth.nix`、`default.nix`、新增测试

### What to build

添加两个基于 `traverse` 实现的元数据操作：`size` 统计节点总数，`depth` 计算树深度。

### Acceptance criteria

- [ ] `size : Tree → Int` 返回树中所有节点（file + dir）的总数
- [ ] `depth : Tree → Int` 返回从根到最深叶子的边数（单节点树 depth = 0）
- [ ] 两个函数在 `default.nix` 中导出
- [ ] 各自带至少 2 个测试用例（简单树、嵌套树）

---

## Slice 7: 测试覆盖扩展

**Blocked by**: None
**涉及层**: `tests/` 下多个新目录

### What to build

补充边界场景和代数定律测试，提升测试覆盖率。

### Acceptance criteria

- [ ] 空目录加载测试：`load { src = emptyDir }` 返回 `{ type = "dir", children = [] }`
- [ ] 深层嵌套测试：3 层以上目录的 load/toAttrset/map/filter
- [ ] filter 返回空树测试：所有节点被过滤后的结果
- [ ] fold 非结合操作测试：验证累加顺序
- [ ] 代数定律测试：`map id tree == tree`、`filter p . filter q == filter (\x -> p x && q x)`

---

## Slice 8: flatten 行为审查

**Blocked by**: None（需设计决策）
**涉及层**: `flatten.nix`、相关测试

### What to build

审查当前 `flatten` 包含根目录节点的设计是否合理。根据决策结果决定是否修改实现和测试。

### Acceptance criteria

- [ ] 明确 flatten 的语义：是否包含 dir 节点（当前行为：包含根 dir）
- [ ] 如需修改，更新 `flatten.nix` 实现和 `tests/flatten/` 测试
- [ ] 如保持现状，在 `CONTEXT.md` 中补充说明 flatten 的语义
