/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan no matching constructor for call 'Box'

// gc-issue-1336-member-init-ctor-mismatch: a member initializer is matched against the modal constructor surface of the class
// Class C provides only a local! constructor, so member b must be constructed in local! mode; the
// initializer Box() only offers a plain ~local constructor and cannot satisfy it, so the class body
// is rejected. Failure signal: if the member initializer stops being matched against the modal
// constructor surface again, the class compiles and this case turns red.
// Steps:
//   1. Declare: class Box with init() only and class C with public var b = Box() plus exclave init(this @ local!).
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "no matching constructor for call 'Box'" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class Box {
    init() {}
}
class C {
    public var b = Box()
    exclave init(this @ local!) {}
}

main(): Int64 {
    let c = C() @ local!
    return 0
}
