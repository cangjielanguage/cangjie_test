// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: extend_generic_pattern_copyable_import.pkg.cj
// EXEC: %compiler %local extend_generic_pattern_copyable_import.pkg.cj %compile_lib_opt -o copy_extension.%middle
// ERRCHECK: %compiler %local %f copy_extension.%middle -Woff all %diag_json 2>&1

import copy_extension.*

main() {
    let nonmatching: S<String, Int64> @local? = S<String, Int64>()
    let rejected: S<String, Int64> @local! = nonmatching
}

// ASSERT: scan "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 1,
