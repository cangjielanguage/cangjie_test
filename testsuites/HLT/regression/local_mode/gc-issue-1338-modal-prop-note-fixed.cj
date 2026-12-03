/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan no matching prop accessor for call 'p'
// ASSERT: scan-not found candidate

// gc-issue-1338-modal-prop-note-fixed: the modal prop mismatch diagnostic does not claim a candidate
// Reading prop p (local!) through a ~local receiver is a genuine no-match error, and the diagnostic
// must not attach the found-candidate note, since no candidate exists for this access. Failure
// signal: if the resolver re-attaches the found-candidate note to the mode-mismatched prop access,
// the note reappears and this case turns red.
// Steps:
//   1. Declare: class C with prop p: Int64 @ local!; main reads c.p on the ~local receiver c = C().
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "no matching prop accessor for call 'p'" and the output contains no "found candidate" (compile stage); mapped to the EXEC-PIPE-1 scan lines.
class C {
    prop p: Int64 @ local! {
        get() { 7 }
    }
}

main(): Int64 {
    let c = C()
    let x: Int64 = c.p
    if (x == 7) { println("TRACE_OK") }
    return 0
}
