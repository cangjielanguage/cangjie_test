/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan spec_ok_passed=true
// ASSERT: scan spec_wrong_passed=false

// TC-UTC-094: an explicit sequential spec replaces the auto-spec and is honored verbatim
// Intent: Pin that sequentialSpec supplies the validator's reference implementation — a spec mirroring the SUT semantics reproduces every recorded old-value result (the scenario passes) while a deliberately wrong spec cannot reproduce them (the scenario fails through the validator alone); the wrong-spec run passing, or the right-spec run failing, means the explicit-spec dispatch regressed.
// Spec: stress doc DT overview (sequential_spec_test: explicit spec equivalence and wrong-spec detection); intro doc section 4.3 (the validator re-executes against the reference implementation)
// Steps:
//   1. Declare: a Counter SUT and a MirrorCounter spec state; two scenarios whose two actors each record the old value of fetchAdd(1); the ok leg's spec models fetchAdd(1), the wrong leg's spec models fetchAdd(2); both legs keep the same correct verify; the printed verdicts are the assertion surface.
//   2. Trigger: run both scenarios 5 iterations each in PCT mode with sequentialSpec installed (an explicit spec overrides the auto validator).
//   3. Assert: scan "spec_ok_passed=true" (the mirror reproduces the recorded pair under some sequential order) and "spec_wrong_passed=false" (the wrong spec mismatches; the SUT itself is correct, so only the validator can fail it).

import std.sync.*
import stdx.unittest.concurrent.*

class Counter {
    let v = AtomicInt64(0)
}

class MirrorCounter {
    let v = AtomicInt64(0)
}

main(): Int64 {
    let ok = scenario("spec_ok").mode(PCT).iterations(5)
        .withState { => Counter() }
        .actor { s =>
            s.v.fetchAdd(1)
        }
        .actor { s =>
            s.v.fetchAdd(1)
        }
        .sequentialSpec(
            { => MirrorCounter() },
            { st, _ => execResultOf({ => st.v.fetchAdd(1) }) }
        )
        .verify { s => s.v.load() == 2 }
        .build().run()
    println("spec_ok_passed=${ok.passed}")

    let wrong = scenario("spec_wrong").mode(PCT).iterations(5)
        .withState { => Counter() }
        .actor { s =>
            s.v.fetchAdd(1)
        }
        .actor { s =>
            s.v.fetchAdd(1)
        }
        .sequentialSpec(
            { => MirrorCounter() },
            { st, _ => execResultOf({ => st.v.fetchAdd(2) }) }
        )
        .verify { s => s.v.load() == 2 }
        .build().run()
    println("spec_wrong_passed=${wrong.passed}")

    if (ok.passed && !wrong.passed) {
        return 0
    }
    return 1
}
