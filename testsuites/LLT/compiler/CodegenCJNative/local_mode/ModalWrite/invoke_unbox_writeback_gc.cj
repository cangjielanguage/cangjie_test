// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 接口 mut 方法经 invoke wrapper 的 unbox 写回路径。
// 对 `@local!` 结构体调用 `mut` 虚方法时，编译器把 `this` 装箱后在调用后把修改写回
// 原对象；写回目标是 region 内的结构体载荷，其引用槽是 region->heap 边，必须走
// maybe.local.write.generic 登记。若退回普通 gcwrite.generic，GC 从区域对象看不到
// 被写入的 Target，会在其仍被引用时执行终结器（或在本机 debug runtime 下直接
// FATAL: Barrier::WriteGeneric does not support local object）。
// 断言：
//   1) 两处 region->heap 的泛型写各产生一次 maybe.local.write.generic：
//      setTarget 内的字段写（this.t = Some(t)）与 unbox 写回，合计 2 次调用；
//   2) 不出现普通 gcwrite.generic；
//   3) 端到端：after=0 且写回后仍可读到 magic。

// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-2 call void @llvm.cj.maybe.local.write.generic
// ASSERT: scan-not call void @llvm.cj.gcwrite.generic

import std.runtime.*

var finCount: Int64 = 0
var sink: Int64 = 0

class Target {
    public var magic: Int64
    public init(m: Int64) { this.magic = m }
    ~init() {
        if (this.magic == 987654) {
            finCount += 1
        }
    }
}

interface IMut {
    mut func setTarget(this @ local?, t: Target): Unit
}

struct Holder <: IMut {
    public var pad: Int64 = 123
    public demode var t: ?Target = None
    public exclave init(this @ local!) {}
    public mut func setTarget(this @ local?, t: Target): Unit {
        this.t = Some(t)
    }
}

class Outer<T> {
    public var item: T
    public exclave init(this @ local!, item: T @ local!) {
        this.item = item
    }
}

exclave func mutateItem<T>(o: Outer<T> @ local!): Outer<T> @ local! where T <: IMut {
    o.item.setTarget(Target(987654))
    return o
}

exclave func makeOuter(): Outer<Holder> @ local! {
    let o = Outer<Holder>(Holder() @ local!) @ local!
    return mutateItem<Holder>(o)
}

func clobberStack(depth: Int64): Int64 {
    var a = depth + 1
    var b = depth + 2
    sink += a
    if (depth <= 0) { return a + b }
    return a + b + clobberStack(depth - 1)
}

func clobberAndGC(): Int64 {
    let k = clobberStack(64)
    var acc: Int64 = k
    for (i in 0..200000) {
        let tmp = Target(i)
        acc += tmp.magic
    }
    gc(heavy: true)
    sleep(Duration.millisecond * 100)
    return acc
}

main(): Int64 {
    let o2 = makeOuter()
    let before = finCount
    let _ = clobberAndGC()
    let after = finCount
    let m = match (o2.item.t) {
        case Some(v) => v.magic
        case None => -1
    }
    println("before=${before};after=${after};magic=${m}")
    if (before == 0 && after == 0 && m == 987654) {
        println("GOOD")
        return 0
    }
    println("BAD")
    return 1
}
