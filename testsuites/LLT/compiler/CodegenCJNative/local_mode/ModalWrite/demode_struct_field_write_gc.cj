// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: local! 对象的值类型成员写入（issue #1521）。
// `h.box = DemodeBox(Node(43)) @local!` 是对 local! 对象值类型字段的整体写入；
// 成员类型 DemodeBox @local! 虽然本身是 MUST，但其内部 demode 字段 `n` 是堆引用，
// 聚合屏障会逐槽检查并按需登记 region->heap 边，必须走 maybe.local.write.struct。
// 嵌套值类型成员 `Wrap { var inner: DemodeBox }` 同样需要递归判定到内层 demode。
// 断言：
//   1) 构造器与赋值共产生 maybe.local.write.struct（5 次调用 + 1 条声明）；
//   2) 不出现普通 gcwrite.struct；
//   3) 端到端结果正确（43/44）。

// LEVEL: 0
// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-6 llvm.cj.maybe.local.write.struct
// ASSERT: scan-not call void @llvm.cj.gcwrite.struct

class Node {
    public var id: Int64
    public init(id: Int64) { this.id = id }
}

struct DemodeBox {
    public demode var n: Node
    public init(n: Node) { this.n = n }
    public exclave init(this @local!, n: Node) { this.n = n }
}

struct Wrap {
    public var inner: DemodeBox
    public exclave init(this @local!, inner: DemodeBox @local!) { this.inner = inner }
}

class LocalHolder {
    public var box: DemodeBox
    public var w: Wrap
    public exclave init(this @local!, box: DemodeBox @local!, w: Wrap @local!) {
        this.box = box
        this.w = w
    }
}

main(): Int64 {
    let b = DemodeBox(Node(42)) @local!
    let w: Wrap @local! = Wrap(b) @local!
    let h = LocalHolder(b, w) @local!
    h.box = DemodeBox(Node(43)) @local!
    h.w = Wrap(DemodeBox(Node(44)) @local!) @local!
    println("${h.box.n.id} ${h.w.inner.n.id}")
    if (h.box.n.id == 43 && h.w.inner.n.id == 44) {
        println("GOOD")
        return 0
    }
    println("BAD")
    return 1
}
