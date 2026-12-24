// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: basepkg.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt basepkg.cj -o basepkg.%middle
// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

import basepkg.I

type Wrapped = (I)

struct Direct <: I {}
struct S <: Wrapped {}
class C <: Wrapped {}
interface J <: Wrapped {}
enum E <: Wrapped { A }
struct X {}
extend X <: Wrapped {}
class Y {}
extend Y <: Wrapped {}

// ASSERT: scan-7 sema_cannot_inherit_sealed
// ASSERT: scan "Errors": 7
