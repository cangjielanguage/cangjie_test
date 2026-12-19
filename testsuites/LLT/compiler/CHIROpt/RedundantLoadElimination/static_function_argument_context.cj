// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

class C<T> {
    public static func consume(callback: () -> Int64, depth: Int64): Int64 {
        if (depth > 0) { return consume(callback, depth - 1) }
        return callback()
    }
}
class B {
    public static func value(): Int64 { 10 }
    public static func use(): Int64 {
        let callback = value
        let direct = callback()
        let normal = C<Int64>.consume(callback, 1)
        try {
            let caught = C<Bool>.consume(callback, 1)
            return direct + normal + caught
        } catch (_: Exception) { return -1 }
    }
}
main(): Int64 {
    if (B.use() != 30) { return 1 }
    return 0
}
