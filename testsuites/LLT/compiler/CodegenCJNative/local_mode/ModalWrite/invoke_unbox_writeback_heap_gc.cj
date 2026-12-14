// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 接口 mut 方法 unbox 写回的对照用例。
// 接收者声明为 `this @ ~local`（确定在堆上）时，写回目标是 heap 对象，必须保持普通
// gcwrite.generic，不能因为修复 local 场景而把写回屏障一律升级为 maybe-local
// （heap->heap 无需登记，还会多一次运行期判断）。写回屏障应跟随接收者的静态模态。
// 断言：
//   1) 泛型写回仍是普通 gcwrite.generic（3 次调用：Outer 构造 + 正常和异常出口写回）；
//   2) 全程不出现 maybe.local.write.generic；
//   3) 端到端写回后可读到 magic。

// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-3 call void @llvm.cj.gcwrite.generic
// ASSERT: scan-not call void @llvm.cj.maybe.local.write.generic

class Target {
    public var magic: Int64
    public init(m: Int64) { this.magic = m }
}

interface IMut {
    mut func setTarget(this @ ~local, t: Target): Unit
}

struct Holder <: IMut {
    public demode var t: ?Target = None
    public init() {}
    public mut func setTarget(this @ ~local, t: Target): Unit {
        this.t = Some(t)
    }
}

class Outer<T> {
    public var item: T
    public init(item: T) { this.item = item }
}

func mutateItemHeap<T>(o: Outer<T>): Outer<T> where T <: IMut {
    o.item.setTarget(Target(7))
    return o
}

main(): Int64 {
    let o = Outer<Holder>(Holder())
    let r = mutateItemHeap<Holder>(o)
    let v = match (r.item.t) {
        case Some(x) => x.magic
        case None => -1
    }
    println("v=${v}")
    if (v == 7) {
        println("GOOD")
        return 0
    }
    println("BAD")
    return 1
}
