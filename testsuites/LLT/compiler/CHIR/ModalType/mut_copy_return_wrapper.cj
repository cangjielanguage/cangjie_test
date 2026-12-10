// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %local %cmp_opt %f %dumpCHIRDebug -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %python pick_defination.py mut_copy_return_wrapper_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CMN7default5Maker4makeHv$N7default6HolderE$CN7default5MakerE" | compare %f
// ASSERT: scan-not StartRegion()
// ASSERT: scan-not EndRegion()
// EXEC: %compiler %local %cmp_opt %enableO2 %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface I { func get(this @local?): Int64 }
struct S <: Copyable & I {
    let value: Int64
    init(value: Int64) { this.value = value }
    public func get(this @local?): Int64 { value }
}
interface Maker {
    mut func make(): ?I @local? { build() }
    mut func build(): S
}
struct Holder <: Maker {
    var seed: Int64 = 7
    public mut func build(): S {
        seed++
        S(seed)
    }
}
func clobber(): ?I @local? { S(-1) }

main(): Int64 {
    var holder = Holder()
    let result = holder.make()
    for (_ in 0..32) { clobber() }
    match (result) {
        case Some(value) => if (value.get() != 8 || holder.seed != 8) { return 1 }
        case None => return 2
    }
    0
}
