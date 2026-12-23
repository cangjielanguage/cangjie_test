// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A capture of a mutable variable in a default parameter value is a capture of the function.
func outer(): () -> Int64 {
    var v = 10
    func h(a!: Int64 = {
        =>
            v += 1
            v
    }()): Int64 {
        a
    }
    func g(): Int64 {
        h()
    }
    return g
}

func outerOk(): () -> Int64 {
    let v = 10
    func h(a!: Int64 = {=> v + 1}()): Int64 {
        a
    }
    func g(): Int64 {
        h()
    }
    return g
}

func outerLocal(): () -> Int64 {
    var v = 20
    func h(a!: Int64 = {
        =>
            func inl(): Int64 {
                v += 1
                v
            }
            inl()
    }()): Int64 {
        a
    }
    return {=> h()}
}

main() {
    var race = 0
    func hr(a!: Int64 = {
        =>
            race += 1
            race
    }()): Int64 {
        a
    }
    let f = spawn {
        hr()
    }
}

// ASSERT: scan g captured a mutable variable transitively, g cannot be used as a return value
// ASSERT: scan-1 error: lambda captured a mutable variable transitively, lambda cannot be used as a return value
// ASSERT: scan-1 capture_var_in_default_param.cj:48:12:
// ASSERT: scan-1 capture_var_in_default_param.cj:60:19:
// ASSERT: scan 3 errors generated
