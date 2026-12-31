// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Plain {
    static func pick(x: Int64): Int64 { x + 1 }
}

interface Generic {
    static func pick<T>(x: Int64): Int64 { x + 2 }
}

class Direct <: Plain {}
extend Direct <: Generic {}

class Reverse <: Generic {}
extend Reverse <: Plain {}

main(): Int64 {
    // The explicit type argument selects the generic method in either inheritance order.
    if (Direct.pick<Int64>(40) != 42 || Reverse.pick<Int64>(40) != 42) {
        return 1
    }
    if (Direct.pick(40) != 41 || Reverse.pick(40) != 41) {
        return 2
    }
    0
}
