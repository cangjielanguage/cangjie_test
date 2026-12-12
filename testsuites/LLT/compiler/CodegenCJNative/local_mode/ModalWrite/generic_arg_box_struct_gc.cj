// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 值类型实参传给泛型形参时的装箱（IRBuilder2::FixFuncArg，回归 issue #1510）。
// `boxGeneric<PairS>(p)` 把 `PairS @local!` 值传给它 `T @local?` 的形参，CodeGen 按
// 源值模态把盒子分配在 local 区域（alloca.local.generic）。盒子的 payload 是 PairS 的
// demode 字段：region 里的 heap 引用槽必须走 maybe.local.write.struct 登记，否则 GC
// 从区域对象看不到该堆对象，翻搅后终结器提前执行、内存被复用。
// 断言：
//   1) 装箱 payload 写产生 maybe.local.write.struct（1 次调用），且不退回普通
//      gcwrite.struct / gcwrite.generic；
//   2) 端到端单独判定存活性：在最后一次合法读取之前若已观察到该对象的终结
//      事件（finCount != 0）即失败；读取之后的正常终结不算失败。仅比对读回
//      的值不足以发现问题——原始 issue 的现象正是"先 FINALIZED、之后仍读到
//      42"（对象已终结但内存尚未复用）。

// LEVEL: 0
// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-1 call void @llvm.cj.maybe.local.write.struct
// ASSERT: scan-not call void @llvm.cj.gcwrite.struct
// ASSERT: scan-not call void @llvm.cj.gcwrite.generic

import std.runtime.*

var finCount: Int64 = 0

class Cell {
    var v: Int64
    init(x: Int64) { v = x }
    ~init() {
        if (v == 42) {
            finCount += 1
            println("FINALIZED Cell(${v})")
        }
    }
}

class Junk {
    var v: Int64
    init(x: Int64) { v = x }
}

struct PairS {
    demode var c: Cell
    exclave init(this @local!, c: Cell) { this.c = c }
}

@Attribute[NoInline]
func boxGeneric<T>(x: T @local?): Any @local? { x }

@Attribute[NoInline]
exclave func build(i: Int64): Any @local? {
    let p: PairS @local! = PairS(Cell(i)) @local!
    return boxGeneric<PairS>(p)
}

@Attribute[NoInline]
func churn(n: Int64): Unit {
    var i = 0
    while (i < n) {
        let c = Junk(9)
        i += 1
    }
}

main(): Int64 {
    let a: Any @local? = build(42)
    churn(2000000)
    for (_ in 0..5) {
        for (i in 0..2000) {
            let _ = Array<Int64>(100, repeat: i)
        }
        gc(heavy: true)
    }
    if (finCount != 0) {
        println("BAD: target finalized before read")
        return 1
    }
    match (a as PairS) {
        case Some(r) =>
            println("v=${r.c.v}")
            if (r.c.v == 42) {
                println("GOOD")
                return 0
            }
            println("BAD")
            return 1
        case None =>
            println("None")
            return 1
    }
}
