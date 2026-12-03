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
// TC-CREATOR-029 spawn host = init constructor and prop getter
// with optimization off: creator frames = creator::Baz::init() and creator::Q::p::get(); entry frame keeps the pre-existing $pget synthetic name
// with O2 optimization on: both inline into main, collapsed frames = main@construction/getter call lines; init/prop wait via sleep
// ASSERT: regex An exception has occurred
// (not O2) ASSERT: regex at creator::Baz::init::lambda\.0\(\)\(.*TC-CREATOR-029\.cj:29\)
// (not O2) ASSERT: regex at creator::Baz::init\(\)\(.*TC-CREATOR-029\.cj:28\)
// (not O2) ASSERT: regex at creator::Q::\$pget::lambda\.0\(\)\(.*TC-CREATOR-029\.cj:38\)
// (not O2) ASSERT: regex at creator::Q::p::get\(\)\(.*TC-CREATOR-029\.cj:37\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-029\.cj:46\)
// (O2) ASSERT: regex at creator::main\(\)\(.*TC-CREATOR-029\.cj:48\)

package creator

class Baz {
    init() {
        spawn {
            throw Exception("t11-14i")
        }
    }
}

class Q {
    prop p: Int64 {
        get() {
            spawn {
                throw Exception("t11-14p")
            }
            return 1
        }
    }
}

main(): Int64 {
    let _ = Baz()
    let q = Q()
    let _ = q.p
    sleep(Duration.second)
    return 0
}
