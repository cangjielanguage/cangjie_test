// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: api
// EXEC: %compiler %cmp_opt %compile_lib_opt api/api.cj -o api.%middle
// EXEC: %compiler %cmp_opt %f api.%middle -o %output
// EXEC: %pwd_to_ld_path %run %run_opt %output %run_args

import api.*

main(): Int64 {
    let add: Handler = { x => x + 1 }
    return apply(pass(add)) - 42
}
