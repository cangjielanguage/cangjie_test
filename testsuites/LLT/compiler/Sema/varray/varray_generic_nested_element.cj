// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f --save-temps . -j1 --apc=1 -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler %n.bc -o %n.ll
// EXEC: %cat %n.ll | compare %f
// ASSERT: scan %"VArray.2default:Box<T>" = type
// ASSERT: scan %VArray.2RN7default3BoxIG_El = type
// ASSERT: scan %VArray.2RN7default3BoxIG_ERNat6StringE = type

struct Box<T> {
    let value: Int64
    init(value: Int64) { this.value = value }
}
func pair<T>(first: Int64, second: Int64): VArray<Box<T>, $2> {
    [Box<T>(first), Box<T>(second)]
}
main(): Int64 {
    let first = pair<Int64>(4294967296, 14)
    let second = pair<String>(-3, 7)
    if (first[0].value != 4294967296 || first[1].value != 14 || second[0].value != -3 || second[1].value != 7) {
        return 1
    }
    0
}
