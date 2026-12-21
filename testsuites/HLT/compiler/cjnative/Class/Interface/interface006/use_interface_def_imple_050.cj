/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface faterInterface<T> {
    prop b1: Int64 {
        get() {
            1
        }
    }
}

interface MyInterface<T> <: faterInterface<T> {
    prop b2: Int64 {
        get() {
            2
        }
    }
}

enum myEnum<T> <: MyInterface<Int64> {
    A
}

main() {
    let enum1: faterInterface<Int64> = myEnum<faterInterface<Int64>>.A
    let enum2: MyInterface<Int64> = myEnum<faterInterface<Int64>>.A
    let enum3: myEnum<faterInterface<Int64>> = myEnum<faterInterface<Int64>>.A

    if (enum1.b1 == 1 && enum2.b2 == 2 && enum3.b1 == 1 && enum3.b2 == 2) {
        return 0
    }
    return 1
}
