// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 泛型接口包装函数装箱 `@local?` 返回值的区域判定。
// `BoxType` 自身无 modal，modal 在其 base 上；`IsLocalRegion(Box<T @local?>)` 应跟随
// base 返回 true，因此盒子落在 region 内、payload 走 maybe.local.write.struct。
// 若按 Box 包装器自身判断（恒 false），盒子会退化为堆分配 + 普通 gcwrite.struct，
// 区域弹出后盒子里的 local 引用即悬挂。
// 断言：
//   0) 盒子分配进 region：llvm.cj.malloc.local.object 共 3 处
//   1) payload 写走 maybe.local.write.struct（1 次调用）；
//   2) 不出现普通 gcwrite.struct；
//   3) 端到端读回 88。

// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: scan-3 llvm.cj.malloc.local.object
// ASSERT: scan-1 call void @llvm.cj.maybe.local.write.struct
// ASSERT: scan-not call void @llvm.cj.gcwrite.struct

interface IGenMaybe<T> {
    func get(this @ local?): T @local?
}

class LocalObj2 {
    public var v: Int64 = 88
    public exclave init(this @ local!) {}
}

struct HolderMaybe {
    public var x: LocalObj2
    public exclave init(this @ local!, x: LocalObj2 @local!) { this.x = x }
}

class ImplMaybe <: IGenMaybe<HolderMaybe> {
    public exclave func get(this @ local?): HolderMaybe @local? {
        let obj = LocalObj2() @ local!
        return HolderMaybe(obj) @local!
    }
}

main(): Int64 {
    let i: IGenMaybe<HolderMaybe> = ImplMaybe()
    let h = i.get()
    println(h.x.v)
    if (h.x.v == 88) {
        println("GOOD")
        return 0
    }
    println("BAD")
    return 1
}
