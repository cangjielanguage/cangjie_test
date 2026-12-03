/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan unexpected modal type here

// gc-issue-1293-modal-subtype-position: a modal type in a subtype relation or constraint position is rejected
// Modal types may not mark a type in a supertype position, an extend clause, or a generic constraint,
// so every spelling in the file (extend Int64 <: I @ local?, class K <: O @ ~local & I @ local!,
// class C <: I @ local?, where T <: I @ local?) must fail compilation. Failure signal: if the subtype
// and constraint positions stop checking for modal types again, the file compiles and this case turns
// red.
// Steps:
//   1. Declare: interface I and the four subtype/constraint spellings listed above.
//   2. Trigger: compile the file; the compiler reports the first illegal spelling.
//   3. Assert: compilation fails with "unexpected modal type here" (compile stage); mapped to the EXEC-PIPE-1 scan line.
interface I {}

extend Int64 <: I @ local? {}

open class O {}

class K <: O @ ~local & I @ local! {}

class C <: I @ local? {}

class W<T> where T <: I @ local? {}

main(): Int64 {
    return 0
}
