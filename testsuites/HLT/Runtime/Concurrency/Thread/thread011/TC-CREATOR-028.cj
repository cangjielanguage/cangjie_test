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
// TC-CREATOR-028 spawn host = static member function and generic class member function
// with optimization off: creator frames = creator::Bar::launch() and creator::G<...>::launch() (generic abbreviation convention)
// with O2 optimization on: both inline into main, collapsed frames = main@each call line
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::Bar::launch::lambda\.0\(\)\(.*TC-CREATOR-028\.cj:29\)
// (not O2) ASSERT: regex at creator::Bar::launch\(\)\(.*TC-CREATOR-028\.cj:28\)
// (not O2) ASSERT: regex at creator::G<\.\.\.>::launch::lambda\.0\(\)\(.*TC-CREATOR-028\.cj:38\)
// (not O2) ASSERT: regex at creator::G<\.\.\.>::launch\(\)\(.*TC-CREATOR-028\.cj:37\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-028\.cj:45\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-028\.cj:46\)

package creator

class Bar {
    static func launch(): Unit {
        let fut = spawn {
            throw Exception("t11-13s")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

class G<T> {
    func launch(): Unit {
        let fut = spawn {
            throw Exception("t11-13g")
        }
        try { fut.get() } catch (e: Exception) {}
    }
}

main(): Int64 {
    Bar.launch()
    G<Int64>().launch()
    return 0
}
