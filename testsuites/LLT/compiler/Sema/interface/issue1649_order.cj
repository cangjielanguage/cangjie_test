// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I1 { func foo(): Int64 { 1 } }
interface I2 { func foo(): Int64 { 2 } }
interface I3 { func foo(): Int64 }

class C123 <: I1 & I2 & I3 {}
class C132 <: I1 & I3 & I2 {}
class C213 <: I2 & I1 & I3 {}
class C231 <: I2 & I3 & I1 {}
class C312 <: I3 & I1 & I2 {}
class C321 <: I3 & I2 & I1 {}
interface Combined <: I1 & I2 & I3 {}

main() {}

// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'C123'
// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'C132'
// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'C213'
// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'C231'
// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'C312'
// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'C321'
// ASSERT: scan-1 error: interface function 'foo(): Int64' must be implemented in 'Combined'
