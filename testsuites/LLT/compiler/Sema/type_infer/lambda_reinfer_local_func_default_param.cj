// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A local function with default parameters declared in a lambda body must keep them
// when the lambda's parameter type is solved and the body is re-inferred. The default
// parameter sugar is built in PrepareTypeCheck and FuncParam::Clear() drops HAS_INITIAL,
// so the re-check used to reject the call as missing an argument. Covers a positional
// default, a named argument selecting one of multiple defaults, and a default value that
// references the lambda parameter being re-inferred.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

func positionalDefault(): Int64 {
    let funcF = {
        x => {z: Int64 => z}({
            x: Int16 =>
                func local(a!: Int64 = 7): Int64 {
                    a
                };
                local()
        }(x))
    }
    return funcF(0)
}

func namedDefault(): Int64 {
    let funcF = {
        x => {z: Int64 => z}({
            x: Int16 =>
                func local(a!: Int64 = 7, b!: Int64 = 2): Int64 {
                    a + b
                };
                local(b: 5)
        }(x))
    }
    return funcF(0)
}

func defaultRefersToLambdaParam(): Int64 {
    let funcF = {
        y => {z: Int64 => z}({
            w: Int16 =>
                func local(a!: Int16 = y): Int64 {
                    Int64(a)
                };
                local()
        }(y))
    }
    return funcF(Int16(7))
}

main(): Int64 {
    if (positionalDefault() != 7 || namedDefault() != 12 || defaultRefersToLambdaParam() != 7) {
        return 1
    }
    return 0
}
