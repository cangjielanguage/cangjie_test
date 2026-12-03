/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan 'Copyable' can only be used as a struct supertype or a generic upper bound

// gc-issue-1309-copyable-tuple-annotation: Copyable is rejected in a tuple type annotation
// Copyable may only be used as a struct supertype or a generic upper bound, so annotating a tuple
// destructuring pattern with (Copyable, (Copyable, Copyable)) must fail compilation. Failure signal:
// if the Copyable admission check starts accepting tuple type positions again, the binding compiles
// and this case turns red.
// Steps:
//   1. Declare: main binding let (a, (b, c)): (Copyable, (Copyable, Copyable)) = (1, (2, 3)).
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "'Copyable' can only be used as a struct supertype or a generic upper bound" (compile stage); mapped to the EXEC-PIPE-1 scan line.
main(): Unit {
    let (a, (b, c)): (Copyable, (Copyable, Copyable)) = (1, (2, 3))
}
