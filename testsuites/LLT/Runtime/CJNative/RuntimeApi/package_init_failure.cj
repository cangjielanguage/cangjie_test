// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux) EXEC: %compiler %cmp_opt %compile_shared_lib_opt failing_package.cj -o failing_package.%dylib_suffix
// (Linux) EXEC: %compiler %cmp_opt %compile_shared_lib_opt working_package.cj -o working_package.%dylib_suffix
// (Linux) EXEC: %cpfile working_package.%dylib_suffix duplicate_package.%dylib_suffix
// (Linux) EXEC: %compiler %cmp_opt driver.cj -o %output
// (Linux) RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: regex ^failing_package:.*Failed to load package
// ASSERT: regex ^failing_package:.*is already loaded
// ASSERT: scan working_package: 42
// ASSERT: regex ^duplicate_package:.*is already loaded
// ASSERT: scan-not An exception has occurred

// SEPARATE-FILE: failing_package.cj
package failing_package

import std.convert.*

public let initializedValue = Int64.parse("invalid integer")

// SEPARATE-FILE: working_package.cj
package working_package

public let initializedValue = 42

// SEPARATE-FILE: driver.cj
import std.reflect.*

main(): Unit {
    // Retry the failed initializer before loading a working package and its duplicate.
    for (name in ["failing_package", "failing_package", "working_package", "duplicate_package"]) {
        try {
            let info = PackageInfo.load(name)
            let value = info.getVariable("initializedValue").getValue() as Int64
            println("${name}: ${value.getOrThrow()}")
        } catch (e: ReflectException) {
            println("${name}: ${e.message}")
        }
    }
}
