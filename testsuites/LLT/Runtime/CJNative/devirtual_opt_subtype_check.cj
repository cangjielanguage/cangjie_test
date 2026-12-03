// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// The `Object` and `Any` type infos are declared in std.core and have no
// initializer here. CJDevirtualOpt must leave the check to the runtime.
// EXEC: %compiler %cmp_opt %f -o %n.o0
// RUN-EXEC: %run %run_opt %n.o0
// EXEC: %compiler %cmp_opt %f %enableO2 -o %n.o2
// RUN-EXEC: %run %run_opt %n.o2

main(): Int64 {
    let f: Any = acceptAny
    // Parameter contravariance requires Object <: Any, which holds at runtime.
    return match (f) {
        case _: (Object) -> Unit => 0
        case _ => 1
    }
}

func acceptAny(_: Any): Unit {}
