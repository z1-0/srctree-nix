# Haumea Tree Traversal

在 haumea 的 filesystem-based module system 之上构建的遍历库。
核心思想是：让树的每个节点成为一个显式的 Node，提供通用的遍历与转换操作。

## Language

### Structure

**Decorated Tree**:
每个节点都是 Node 的树。与 haumea 的「纯 attrset」输出不同，
Decorated Tree 保留每个节点的 path 和 type 信息。

**Node**:
Decorated Tree 中的一个节点。承载两类属性：
_综合属性（synthesized）_: content（仅 file node）或 children（dir node）
_继承属性（inherited）_: path, type
_Avoid_: Entry, Item

**Path**:
Node 对应的文件系统路径。对 file node 是文件路径，对 dir node 是目录路径。

**Tree**:
Decorated Tree 的根 Node，在签名中表徵整棵树。

### Type

**File / Leaf**:
叶子节点。没有 children，持有 content——loader/matcher 的返回值（已 fix）。

**Dir / Branch**:
分支节点。不持有 content，通过 children 列表表达子结构。

## Traversal API

### 底层原语

```
traverse : {
  onLeaf   : Node → b
  onBranch : Node → [b] → b
} → Tree → b
```

唯一的递归骨架。`onLeaf` 控制叶子怎么变，`onBranch` 控制分支拿到已处理完的子结果后怎么组合。
其他操作都基于它实现。

### 高层操作

```
map     : (Node → Node) → Tree → Tree
filter  : (Node → Bool)  → Tree → Tree
fold    : (acc → Node → acc) → acc → Tree → acc
flatten : Tree → [Node]
```
