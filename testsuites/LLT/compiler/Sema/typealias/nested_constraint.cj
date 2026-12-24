// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

interface I { }
class NotI { }
class G<T> where T <: I { }
type NX<X> = Option<G<X>>
func use(x: NX<NotI>): Int64 { 0 }
main(): Int64 { 0 }

// ASSERT: scan sema_generic_type_argument_not_match_constraint
// ASSERT: scan "Errors": 1
