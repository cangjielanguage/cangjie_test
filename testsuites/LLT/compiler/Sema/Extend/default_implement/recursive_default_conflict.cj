// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan-2 interface function 'foo(): Unit' must be implemented in 'extend Base'

interface I1 { func foo(): Unit {} }
interface I2 { func foo(): Unit {} }

open class Base {}
// Checking Derived recursively visits both extensions before their top-level checks.
class Derived <: Base {}
extend Base <: I1 {}
extend Base <: I2 {}

main() {}
