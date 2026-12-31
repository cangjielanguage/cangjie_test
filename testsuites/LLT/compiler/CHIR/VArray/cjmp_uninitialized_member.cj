// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// SEPARATE-FILE: common/common.cj
// EXEC: %compiler %cmp_opt --experimental --output-type=chir common/common.cj --output-dir=common
package uninit_member

common public class Holder {
    public var direct: VArray<Int64, $2>
    public var inTry: VArray<Int64, $2>
    public var first: Int64 = if (true) {
        direct[0] = 42
        1
    } else {
        0
    }
    public var second: Int64 = try {
        inTry[1] = 99
        2
    } catch (_: Exception) {
        0
    }

    public init() {
        direct = [0, 0]
        inTry = [0, 0]
    }
}

// SEPARATE-FILE: specific.cj
// ERRCHECK: %compiler %cmp_opt --experimental specific.cj --common-part-cjo=common/uninit_member.cjo --common-part-chir=common/uninit_member.chir -o %output
// ASSERT: scan-1 error: variable 'direct' is used before initialization
// ASSERT: scan-1 error: variable 'inTry' is used before initialization
// ASSERT: scan-1 2 errors generated, 2 errors printed.
package uninit_member

specific public class Holder {}

main() {
    println(Holder().first)
}
