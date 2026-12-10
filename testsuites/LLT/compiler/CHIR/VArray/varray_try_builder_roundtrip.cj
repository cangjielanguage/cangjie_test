// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// SEPARATE-FILE: common/common.cj
// EXEC: %compiler -O0 --experimental --output-type=chir common/common.cj --output-dir=common
package varray_roundtrip

public func sum(base: Int64): Int64 {
    try {
        let values = VArray<Int64, $3>({ i => base + i })
        values[0] + values[2]
    } catch (e: Exception) {
        -1
    }
}

public func caught(): Int64 {
    try {
        let values = VArray<Int64, $3>({ i =>
            if (i == 1) {
                throw Exception("stop")
            }
            i
        })
        values[2]
    } catch (e: Exception) {
        42
    }
}

// SEPARATE-FILE: main.cj
// EXEC: %compiler -O0 --experimental main.cj --common-part-cjo=common/varray_roundtrip.cjo --common-part-chir=common/varray_roundtrip.chir -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
12,42
*/
// EXEC: %compiler -O2 --experimental --output-type=chir common/common.cj --output-dir=common
// EXEC: %compiler -O2 --experimental main.cj --common-part-cjo=common/varray_roundtrip.cjo --common-part-chir=common/varray_roundtrip.chir -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
12,42
*/
// EXEC: %compiler -O2 -g --experimental --output-type=chir common/common.cj --output-dir=common
// EXEC: %compiler -O2 -g --experimental main.cj --common-part-cjo=common/varray_roundtrip.cjo --common-part-chir=common/varray_roundtrip.chir -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
12,42
*/
package varray_roundtrip

main() {
    println("${sum(5)},${caught()}")
}
