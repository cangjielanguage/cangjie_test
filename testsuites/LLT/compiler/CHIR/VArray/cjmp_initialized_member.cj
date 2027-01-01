// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// SEPARATE-FILE: common/common.cj
// EXEC: %compiler %cmp_opt -O0 --experimental --output-type=chir common/common.cj --output-dir=common
package init_member

common public class Holder {
    public var arr: VArray<Int64, $2> = [0, 0]
    public var first: Int64 = if (true) {
        arr[0] = 42
        1
    } else {
        0
    }
    public var second: Int64 = try {
        arr[1] = 99
        2
    } catch (_: Exception) {
        0
    }

    public init() {}
}

// SEPARATE-FILE: specific.cj
// EXEC: %compiler %cmp_opt -O0 --experimental specific.cj --common-part-cjo=common/init_member.cjo --common-part-chir=common/init_member.chir -o %output
// EXEC-0: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 --experimental --output-type=chir common/common.cj --output-dir=common
// EXEC: %compiler %cmp_opt -O2 --experimental specific.cj --common-part-cjo=common/init_member.cjo --common-part-chir=common/init_member.chir -o %output
// EXEC-0: %run %run_opt %output %run_args
package init_member

specific public class Holder {}

main(): Int64 {
    let h = Holder()
    if (h.first != 1 || h.second != 2 || h.arr[0] != 42 || h.arr[1] != 99) {
        return 1
    }
    return 0
}
