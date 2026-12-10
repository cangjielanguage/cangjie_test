/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan p0 is Object: true

import std.reflect.*

class C {
    public var p: (Any, Any) = (Object(), Object())
}

main(): Int64 {
    let c = C()
    let cls = ClassTypeInfo.of(c)
    let v = cls.getInstanceVariable("p")
    v.setValue(c, (1,2))
    let p0 = c.p[0]
    println("p0 is Object: ${p0 is Object}")
    return 0
}