// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler --experimental --output-type=obj %f -o main.o
// EXEC: %compiler --experimental --incremental-compile main.o -lcangjie-std-core -o %output
// RUN-EXEC: %run %run_opt %output %run_args

main(): Int64 {
    0
}
