// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Four files overflow the stacks of the parsing threads at the same time. The process must print
// exactly one complete ICE message, exit with 139 and leave no temporary files. The crash is a race,
// so the compilation is repeated.
// https://gitcode.com/Cangjie/cangjie_compiler/issues/2102

// DEPENDENCE: generate_parallel_parse.py
// (Linux) EXEC: %python generate_parallel_parse.py
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC-PIPE-139: TMPDIR=$(pwd)/parallel_tmp %compiler -p parallel_src -o %output 2>&1 | compare %f
// (Linux) EXEC: test -z "$(ls -A parallel_tmp)"
// (Linux) ASSERT: scan-1 Internal Compiler Error
// (Linux) ASSERT: scan-1 Interrupt signal (11) received.\nPlease report this to Cangjie team and include the project. Error Code: 1
// (Linux) ASSERT: scan-not core dumped
