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

func nested(): Int64 {
    func goo<U>(value: U, depth: Int64): U {
        func inner(): Int64 {
            let h = goo<Int64>
            return h(7, 0)
        }
        if (depth > 0 && inner() != 7) { throw Exception("nested specialization") }
        return value
    }
    return goo<Int64>(1, 1)
}
class MyList<T> {
    let value: T
    init(value: T) { this.value = value }
}
extend<T, R> MyList<(T, R)> {
    func pick(first: T, second: R): Int64 {
        func pickOne<U>(value: U): U { value }
        let integer = pickOne<Int64>
        let text = pickOne<String>
        if (text("ok") != "ok") { return -1 }
        return integer(7)
    }
}
main(): Int64 {
    if (nested() != 1 || MyList<(Int64, Bool)>((1, true)).pick(1, true) != 7) { return 1 }
    return 0
}
