// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %enableO2 %cmp_opt %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// EXEC: %compiler -Os %cmp_opt %f -o %output.Os
// EXEC: %run %run_opt %output.Os 2>&1 | compare %f
// EXEC: %compiler -Oz %cmp_opt %f -o %output.Oz
// EXEC: %run %run_opt %output.Oz 2>&1 | compare %f
// ASSERT: scan dead=1
// ASSERT: scan live=5
// ASSERT: scan diff=17
// ASSERT: scan specializations=9,7

// Recursive generic instantiation must be abandoned and handled at runtime
// instead of hanging the compiler. Instantiating the same generic decl with
// unrelated type arguments (diffArgs<Int64> -> diffArgs<String>) still works.

struct Box<T> {}

extend<T> Box<T> {
    func f(): Int64 {
        if (false) {
            return Box<(T, T)>().f()
        }
        return 1
    }

    func g(n: Int64): Int64 {
        if (n > 0) {
            return Box<(T, T)>().g(n - 1)
        }
        return 5
    }
}

func diffArgs<T>(again: Bool): Int64 {
    if (again) {
        return 10 + diffArgs<String>(false)
    }
    if ("value" is T) { return 7 }
    return 9
}

main() {
    println("dead=${Box<Int64>().f()}")
    println("live=${Box<Int64>().g(2)}")
    println("diff=${diffArgs<Int64>(true)}")
    println("specializations=${diffArgs<Int64>(false)},${diffArgs<String>(false)}")
    0
}
