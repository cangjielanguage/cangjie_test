// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A local generic function with a default parameter declared in a lambda body combines
// the generic parameter type built in PreCheck and the default parameter sugar built in
// PrepareTypeCheck. Both must survive the re-inference of the lambda body; clearing them
// used to reject the call because the generic parameter type and HAS_INITIAL were lost.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

func genericDefault(): Int64 {
    let funcF = {
        x => {z: Int64 => z}({
            x: Int16 =>
                func local<T>(v: T, a!: Int64 = 7): Int64 {
                    a
                };
                local<Int16>(0)
        }(x))
    }
    return funcF(0)
}

main(): Int64 {
    if (genericDefault() != 7) {
        return 1
    }
    return 0
}
