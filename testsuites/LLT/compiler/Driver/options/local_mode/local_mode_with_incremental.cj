// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output --experimental --enable-local-mode --incremental-compile
// ASSERT: scan --enable-local-mode and --incremental-compile cannot be used together

main() {}
