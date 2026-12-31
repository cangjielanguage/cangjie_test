// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: sub.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt sub.cj -o sub.%middle
// EXEC: %compiler %cmp_opt sub.%middle %f -o %output
// EXEC: %run %run_opt %output

import sub

@C
func setValue(ptr: CPointer<Int32>): Unit {
    unsafe { ptr.write(99) }
}

main(): Int64 {
    unsafe { setValue(inout sub.g) }
    if (sub.g != 99) {
        return 1
    }
    0
}
