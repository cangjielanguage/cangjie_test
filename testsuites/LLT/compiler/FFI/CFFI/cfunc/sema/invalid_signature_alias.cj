// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

import std.core
import std.core.CFunc as Callback

type Param<T> = ((T) -> Unit)
type Result<T> = (() -> T)
type Bad = (String)

func wrongArg(f: core.CFunc<(Param<String>)>) {}
func unitArg(f: Callback<((Unit) -> Unit)>) {}
func wrongReturn(f: CFunc<Result<String>>) {}
func notFunction(f: core.CFunc<((Bad))>) {}

main() {
    let _ = core.CFunc<(Result<VArray<Int64, $2>>)>(CPointer<Unit>())
    let _ = Callback<Param<Unit>>(CPointer<Unit>())
}

// ASSERT: scan sema_invalid_cfunc_arg_type
// ASSERT: scan-2 sema_cfunc_cannot_have_unit_args
// ASSERT: scan sema_invalid_cfunc_return_type
// ASSERT: scan sema_cfunc_type
// ASSERT: scan sema_varray_in_cfunc
