// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output
// ASSERT: scan-1 interface function 'f(): Int64' must be implemented in 'C'
// ASSERT: scan-1 interface function 'f(): Int64' must be implemented in 'S'
// ASSERT: scan-1 interface function 'f(): Int64' must be implemented in 'I'
// ASSERT: scan-1 3 errors generated

interface MutDefault { mut func f(): Int64 { 1 } }
interface PlainDefault { func f(): Int64 { 2 } }

class C <: MutDefault & PlainDefault {}
struct S <: PlainDefault & MutDefault {}
interface I <: MutDefault & PlainDefault {}

main() {}
