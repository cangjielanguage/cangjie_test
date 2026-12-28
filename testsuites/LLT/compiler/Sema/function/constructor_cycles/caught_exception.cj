// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan caught

func fail(): Unit {
    throw Exception()
}

class C {
    init() {
        try {
            fail()
            makeC()
        } catch (_: Exception) {
            println("caught")
        }
    }
}

func makeC(): C { C() }

main() {
    C()
    ()
}
