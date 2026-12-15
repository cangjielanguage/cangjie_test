// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %local --test %f -o %output
// ERRCHECK: %compiler %cmp_opt %local --test-only %f -o %output
// ERRCHECK: %compiler %cmp_opt %local --export-for-test %f -o %output
// ASSERT: scan --enable-local-mode and --mock cannot be used together

main() {}
