/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
//
// TC-CREATOR-025 spawn host = class member function
// with optimization off: creator frame = creator::Foo::launch()@spawn line, entry frame = Foo::launch::lambda.0@crash line
// with O2 optimization on: single frame = the creator frame (launch survives, its lambda inlines)
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::Foo::launch::lambda\.0\(\)\(.*TC-CREATOR-025\.cj:26\)
// ASSERT: regex at creator::Foo::launch\(\)\(.*TC-CREATOR-025\.cj:24\)

package creator

class Foo {
    func launch(): Unit {
        let fut = spawn {
            let a = 1
            throw Exception("t11-10 a=${a}")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

main(): Int64 {
    Foo().launch()
    return 0
}
