// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %compile_lib_opt %f -o %output

func outer(): Unit {
    var outside = 0
    func h(a!: Int64 = {
        =>
            var local = 0
            func bumpLocal(): Int64 {
                local += 1
                local
            }
            func bumpOutside(): Int64 {
                outside += 1
                outside
            }
            func step(): Int64 {
                bumpLocal()
                bumpOutside()
            }
            step()
    }()): Int64 {
        a
    }
    let f = h
    let _ = f(2)
}

main() {
    outer()
}

// ASSERT: scan-1 error: h captured a mutable variable transitively, h cannot be assigned to a variable
// ASSERT: scan-1 capture_default_local_and_outer.cj:30:13:
// ASSERT: scan-1 1 error generated
