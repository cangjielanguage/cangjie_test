// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package benchpkg

import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BenchCase {
    @Bench
    func benchAdd(): Unit {
        var sum = 0
        for (i in 0..1000) {
            sum += i
        }
    }
}

main(): Int64 {
    return 0
}
