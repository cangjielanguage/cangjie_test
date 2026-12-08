// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f %dumpCHIRDebug -O0 -Woff all -o %output
// EXEC: sed -n '/Func @_CN7default10useNonCopyHv/,/^}/p; /Func @_CN7default7useCopyHv/,/^}/p' copyable_extend_region_CHIR/*SetMemoryRegion.chirtxt | compare %f
// ASSERT: scan Func @_CN7default10useNonCopyHv
// ASSERT: scan Func @_CN7default7useCopyHv
// ASSERT: scan-1 StartRegion()
// ASSERT: scan-1 EndRegion()

struct G<T> {
    let value: T
    exclave init(this @local!, value: T @local!) { this.value = value }
    func get(this @local?): Int64 { 1 }
}

extend<T> G<T> <: Copyable where T <: Copyable {}

exclave func makeNonCopy(): G<String> @local! {
    G<String>("value") @local!
}

func makeCopy(): G<Int64> @local! {
    G<Int64>(1) @local!
}

func useNonCopy(): Int64 {
    let value = makeNonCopy()
    value.get()
}

func useCopy(): Int64 {
    let value = makeCopy()
    value.get()
}

main() {}
