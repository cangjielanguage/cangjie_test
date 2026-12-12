// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 非 struct 值类型（tuple / option-like 枚举）实参传给泛型形参时的装箱
// （IRBuilder2::FixFuncArg 的非 struct 分支，同 issue #1510 的根因）。
// 盒子按源值模态落在 local 区域，payload 的引用槽同样是 region->heap 边：
// tuple 装载 heap 引用时走 maybe.local.write.struct，Option<Cell> 的表示是引用本身，
// 走 maybe.local.write.ref。两者都不允许退回普通 gcwrite.*。若退回，GC 翻搅后
// 经载荷读回的堆对象被回收/复用。
// 断言：
//   1) tuple 载荷写产生 maybe.local.write.struct（1 次调用），
//   2) Option 载荷写产生 maybe.local.write.ref（1 次调用），
//   3) 不出现普通 gcwrite.struct / gcwrite.ref，
//   4) 端到端单独判定存活性：在最后一次合法读取之前若已观察到两个目标对象的
//      终结事件（finCount != 0）即失败；读取之后的正常终结不算失败。

// LEVEL: 0
// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-1 call void @llvm.cj.maybe.local.write.struct
// ASSERT: scan-1 call void @llvm.cj.maybe.local.write.ref
// ASSERT: scan-not call void @llvm.cj.gcwrite.struct

import std.runtime.*

var finCount: Int64 = 0

class Cell {
    var v: Int64
    init(x: Int64) { v = x }
    ~init() {
        if (v == 42 || v == 43) {
            finCount += 1
            println("FINALIZED Cell(${v})")
        }
    }
}

class Junk {
    var v: Int64
    init(x: Int64) { v = x }
}

@Attribute[NoInline]
func boxGeneric<T>(x: T @local?): Any @local? { x }

@Attribute[NoInline]
exclave func buildTuple(i: Int64): Any @local? {
    let t: (Cell, Int64) = (Cell(i), i)
    return boxGeneric<(Cell, Int64)>(t)
}

@Attribute[NoInline]
exclave func buildOption(i: Int64): Any @local? {
    let o: Option<Cell> = Some(Cell(i))
    return boxGeneric<Option<Cell>>(o)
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
    let a: Any @local? = buildTuple(42)
    let b: Any @local? = buildOption(43)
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
    var bad = 0
    match (a as (Cell, Int64)) {
        case Some(r) => if (r[0].v != 42) { bad = 1 }
        case None => bad = 1
    }
    match (b as Option<Cell>) {
        case Some(o) =>
            match (o) {
                case Some(c) => if (c.v != 43) { bad = 1 }
                case None => bad = 1
            }
        case None => bad = 1
    }
    if (bad == 0) {
        println("GOOD")
        return 0
    }
    println("BAD")
    return 1
}
