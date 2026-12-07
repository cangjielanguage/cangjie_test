// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt -O2 %f -o %output %diag_json
// ASSERT: scan-2 sema_unexpected_wrapper
// ASSERT: scan-2 sema_enum_pattern_func_cty_error
// ASSERT: scan sema_missing_entry
// ASSERT: scan "Errors": 5,

foreign enum Direct { Value(Int16) }

foreign {
    enum InBlock { Value(Int16) }
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
