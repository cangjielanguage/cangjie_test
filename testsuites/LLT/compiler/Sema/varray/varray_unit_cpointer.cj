// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

foreign func acceptsPointer(p: CPointer<Unit>): Unit

@C
struct S {
    var pointers = VArray<CPointer<Unit>, $2>(repeat: CPointer<Unit>())
}

main() {
    let returnsUnit: CFunc<() -> Unit> = { => }
    unsafe { returnsUnit() }
    let units = VArray<Unit, $2>(repeat: ())
    if (units.size != 2) { return 1 }
    let nested = VArray<VArray<Unit, $2>, $2>(repeat: units)
    if (nested[0].size != 2) { return 1 }
    let s = S()
    if (s.pointers.size != 2) { return 1 }
    0
}
