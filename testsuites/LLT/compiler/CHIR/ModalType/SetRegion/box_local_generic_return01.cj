// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [看护点]: 泛型接口包装函数把返回的 `@local!` 结构体装箱时，CHIR 的 Box 类型必须携带
// base 的 modal（`Box<HolderLocal @local!>`），而不是裸 `Box<T>`。CHIR 层的
// `IsLocalRegion()`/`IsMustLocalRegion()` 依赖"模态在 Box 的 base 上"这一表示来判断
// 装箱区域（issue #1523）；若包装函数生成的 Box 类型丢掉 modal，后续 SetMemoryRegion
// 与 codegen 都会按堆处理，盒子会把 local 引用带到区域外。
// 断言：
//   1) 包装函数（SetMemoryRegion 阶段）里 Box 节点及其结果类型都带 `@local!`；
//   2) Box 的结果被 Store 到返回槽。

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %n.cj %dumpCHIRDebug %disableFuncInlining -Woff unused -o %output
// RUN-EXEC: %run %run_opt %output
// EXEC: %python pick_defination.py box_local_generic_return01_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CVN7default4Impl3getHWlEv" | compare %f
// ASSERT: scan-1 Box<Struct-_CN7default11HolderLocalE @local!>& = Box(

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

main() {
    let i: IGen<HolderLocal> = Impl()
    let h = i.get()
    println(h.x.v)
}
