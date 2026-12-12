// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: -g 下泛型 struct 的构造/mut 方法走 `$withTI` 调试包装器，调用点会把
// `this` 装箱与回写（Cangjie::CodeGen::ReplaceFunction，issue #1513）。盒子按 `this` 的
// 模态分配在 local 区域，payload 的引用槽（如 K=String 的堆引用）必须走
// maybe.local.write.struct；若退回普通 gcwrite.struct，区域里的 this 对象失去
// region->heap 边登记。两处聚合写各需一次模态感知屏障：step3 装箱 payload 写、
// step5 mut/ctor 回写。
// 断言：
//   1) 上述两处各产生一次 maybe.local.write.struct（共 2 次调用）；
//   2) 端到端单跑一遍确认存活性判定（finCount == 0 才算通过）；该改写路径的
//      敏感性由 maybe_local_write_debug_rewrite.cj（issue #1513）从运行期覆盖，
//      本用例主看护点是上面两条 IR 断言。

// LEVEL: 0
// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %enableCompileDebug %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-2 call void @llvm.cj.maybe.local.write.struct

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

struct G<K> {
    demode var k: Option<K>
    exclave init(this @local!, x: K) { k = Some(x) }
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
    let a: G<Cell> @local! = G<Cell>(Cell(42)) @local!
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
    match (a.k) {
        case Some(c) =>
            println("v=${c.v}")
            if (c.v == 42) {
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
