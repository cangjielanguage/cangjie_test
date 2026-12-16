// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 接口方法包装函数返回 @local! 结构体时的装箱区域。
// 为泛型返回值创建 `Box<T>` 时，BoxType 自身不携带 modal，模态在其 base 类型上（与 RefType
// 相同）。装箱区域必须按 base 的模态决定：若按 BoxType 自己判断，`Box<HolderLocal @local!>`
// 会永远判定为堆，包装函数把含 local 引用的结构体写进堆对象（堆对象持有 local 引用，区域
// 弹出后即悬挂），且 payload 写只能用普通聚合屏障。
// 断言：
//   1) 盒子分配进 region：llvm.cj.malloc.local.object 共 3 处（LocalObj 与 HolderLocal 两次
//      调用 + 1 条声明）；若盒子退回堆分配，计数降为 2，该断言失败；
//   2) 装箱 payload 写走 maybe.local.write.struct（1 次调用）；
//   3) 不出现普通 gcwrite.struct；
//   4) 端到端读回 77。
//   注：不断言全局 scan-not llvm.cj.malloc.object —— Impl() 是普通类，本来就堆分配。

// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-3 llvm.cj.malloc.local.object
// ASSERT: scan-1 call void @llvm.cj.maybe.local.write.struct
// ASSERT: scan-not call void @llvm.cj.gcwrite.struct

interface IGen<T> {
    func get(this @ local?): T @ local!
}

class LocalObj {
    public var v: Int64 = 77
    public exclave init(this @ local!) {}
}

struct HolderLocal {
    public var x: LocalObj
    public exclave init(this @ local!, x: LocalObj @ local!) { this.x = x }
}

class Impl <: IGen<HolderLocal> {
    public exclave func get(this @ local?): HolderLocal @ local! {
        let obj = LocalObj() @ local!
        return HolderLocal(obj) @ local!
    }
}

main(): Int64 {
    let i: IGen<HolderLocal> = Impl()
    let h = i.get()
    println(h.x.v)
    if (h.x.v == 77) {
        println("GOOD")
        return 0
    }
    println("BAD")
    return 1
}
