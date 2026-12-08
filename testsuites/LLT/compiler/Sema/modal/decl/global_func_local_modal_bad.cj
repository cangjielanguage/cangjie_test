// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

@local? func half() {}
@local! func full() {}

main() {}

// ASSERT: scan-2 "DiagKind": "sema_invalid_global_func_mode",
// ASSERT: scan "Errors": 2,
