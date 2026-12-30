// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

//  EXEC: %compiler %cmp_opt %f -O2 --fobf-cf-flatten -o %output
//  EXEC: %run %output | compare %f
// ASSERT: scan sw=4 37 136 br=26 23

var runtimeX: Int64 = 7
var runtimeTrue: Bool = true
var runtimeFalse: Bool = false

@OverflowWrapping
public func f_sw_leaf(x: Int64): Int64 {
    match (x) {
        case 1 => return x * 3 + 1
        case 7 => return x * 5 + 2
        case 19 => return x * 7 + 3
        case 42 => return x * 11 + 4
        case 99 => return x * 13 + 5
        case _ => return x + 99
    }
}

@OverflowWrapping
public func f_bool(b: Bool, x: Int64): Int64 {
    if (b) {
        if (x > 10) {
            if (x > 20) {
                return x + 1
            }
            return x + 2
        }
        return x + 3
    } else {
        if (x < -10) {
            return x - 1
        }
        return x - 2
    }
}

var fp1: (Int64) -> Int64 = f_sw_leaf
var fp2: (Bool, Int64) -> Int64 = f_bool

main(): Int64 {
    println("sw=${fp1(1)} ${fp1(runtimeX)} ${fp1(19)} br=${fp2(runtimeTrue, 25)} ${fp2(runtimeFalse, 25)}")
    return 0
}
