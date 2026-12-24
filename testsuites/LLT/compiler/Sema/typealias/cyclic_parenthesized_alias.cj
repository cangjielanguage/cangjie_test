// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

type A = (B)
type B = A
class C <: A {}
class S {}
extend S <: B {}

// ASSERT: scan-2 sema_typealias_cycle
// ASSERT: scan sema_extend_not_interface
// ASSERT: scan "Errors": 3
