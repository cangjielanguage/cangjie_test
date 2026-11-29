/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: helpers
// NOTE: this file MUST be compiled with --cj-pct — it pins the
// actor-boundary Error handling of the PCT/DPOR window and tails:
// (1) an actor op-body StackOverflowError (an Error, disjoint from
// Exception, so the op-result capture never sees it) rejects the actor's
// future; the drain's Error bracket converts it into the iteration's
// failure, which then rides the failed-iteration result together with
// the recorded schedule (the reproduction artifact) in BOTH modes —
// under DPOR the failed bit set by the window's firstException must
// survive a passing verify (never-lowering form), instead of being
// reassigned away and the failure passing silently;
// (2) a StackOverflowError in the verify block is bracketed by the
// verify/consistency tails of BOTH modes (the Error clause mirrors the
// Exception branch): the failed iteration rides the report with the
// wrapped error rendered as the consistency verdict — instead of the
// raw Error unwinding run() itself;
// (3) a reset-block throw under DPOR becomes that iteration's failed
// result (the beforeSchedule hook's setup bracket), like the pinned PCT
// semantics — run() completes with every completed iteration retained;
// (4) a cycle abort that reaches an actor still parked at its
// REGISTRATION park (never granted) must still unwind it through the
// exit: the run completes with the deadlock verdict instead of
// drainActors waiting forever on a slot stranded Gated.
// EXEC: %compiler %import-stdx-unittest-concurrent %cmp_opt -p helpers %compile_lib_opt --output p.%middle
// EXEC: %compiler %import-stdx-unittest-concurrent %cmp_opt p.%middle --experimental --cj-pct %f -o %output %cmp_utest_opt %enableO2
// RUN-EXEC-PIPE: %set_stdx_path %run %run_opt %output %run_args %run_utest_opt --no-color | compare %f
// ASSERT: scan PASSED: 6

// ASSERT: scan aborted by an Error
// ASSERT: scan StackOverflowError
// ASSERT: scan dpor reset boom
// ASSERT: scan pct_reg_park_abort

import stdx.unittest.concurrent.*
import stdx.concurrent_test_util.*
import std.sync.*

// Non-tail recursion (the accumulator forces a stack frame per call):
// guaranteed stack growth, no tail-call elimination.
func deep(n: Int64): Int64 {
    let r = deep(n + 1)
    r + n
}

@Test
class PctErrorEscapeTests {
    /// A runaway recursion in an actor's operation under PCT: the
    /// StackOverflowError escapes the op wrappers (the op-result capture
    /// sees Exceptions only), rejects the actor's future, and the
    /// drain's Error bracket makes it the iteration's failure — a failed
    /// result riding the report WITH the recorded schedule, instead of
    /// the raw Error unwinding the drain thread and leaking every
    /// still-parked actor.
    @TestCase
    func test_pct_actor_error_escape(): Unit {
        println("Testing PCT drain on an actor's escaping Error (StackOverflowError)...")

        let result = scenario("pct_actor_error_escape")
            .mode(PCT)
            .priorityChangePoints(0)
            .iterations(1)
            .pctSeed(20261126u64)
            .consistencyModel(NoValidation)
            .actor("soe_actor") {
                deep(0)
                0
            }
            .build()
            .run()

        @Assert(!result.passed)
        let reportText = result.report().toString()
        println(reportText)
        @Assert(reportText.contains("aborted by an Error"))
        @Assert(reportText.contains("StackOverflowError"))
        @Assert(result.pctSchedule.isSome())
    }

    /// A runaway recursion in the verify block under PCT: the tail's
    /// Error clause (mirroring the Exception branch) converts the
    /// StackOverflowError into the iteration's failed result with the
    /// wrapped error rendered as the consistency verdict — instead of
    /// the raw Error unwinding run() itself, which no iteration-level
    /// bracket covers on this path.
    @TestCase
    func test_pct_verify_error_escape(): Unit {
        println("Testing PCT verify tail on an escaping Error (StackOverflowError)...")

        let result = scenario("pct_verify_error_escape")
            .mode(PCT)
            .priorityChangePoints(0)
            .iterations(1)
            .pctSeed(20261127u64)
            .consistencyModel(NoValidation)
            .actor {
                0
            }
            .verify {
                deep(0)
                true
            }
            .build()
            .run()

        @Assert(!result.passed)
        let reportText = result.report().toString()
        println(reportText)
        @Assert(reportText.contains("Consistency validation failed"))
        @Assert(reportText.contains("iteration aborted by an Error"))
        @Assert(reportText.contains("StackOverflowError"))
    }

    /// A runaway recursion in an actor's operation under DPOR: the
    /// window's firstException sets the failed bit in afterSchedule, and
    /// a passing verify must NOT lower it (the never-lowering form) —
    /// pre-fix, `failed = !executeVerify(...)` reassigned the bit away
    /// and the SOE passed silently. The failure must surface as the
    /// iteration's failed result carrying BOTH the failing schedule and
    /// the exploration report.
    @TestCase
    func test_dpor_actor_error_escape(): Unit {
        println("Testing DPOR on an actor's escaping Error (StackOverflowError)...")

        let result = scenario("dpor_actor_error_escape")
            .mode(DPOR)
            .iterations(10)
            .consistencyModel(NoValidation)
            .actor("soe_actor") {
                deep(0)
                0
            }
            .build()
            .run()

        @Assert(!result.passed)
        let reportText = result.report().toString()
        println(reportText)
        @Assert(reportText.contains("aborted by an Error"))
        @Assert(reportText.contains("StackOverflowError"))
        @Assert(result.pctSchedule.isSome())
        @Assert(result.dporReport.isSome())
    }

    /// A runaway recursion in the verify block under DPOR: the
    /// afterSchedule tail's Error clause converts the StackOverflowError
    /// into the schedule's failure (the wrapped error rides the
    /// consistency result) — instead of the raw Error unwinding the
    /// exploration driver and run() itself.
    @TestCase
    func test_dpor_verify_error_escape(): Unit {
        println("Testing DPOR verify tail on an escaping Error (StackOverflowError)...")

        let result = scenario("dpor_verify_error_escape")
            .mode(DPOR)
            .iterations(10)
            .consistencyModel(NoValidation)
            .actor {
                0
            }
            .verify {
                deep(0)
                true
            }
            .build()
            .run()

        @Assert(!result.passed)
        let reportText = result.report().toString()
        println(reportText)
        @Assert(reportText.contains("Consistency validation failed"))
        @Assert(reportText.contains("iteration aborted by an Error"))
        @Assert(reportText.contains("StackOverflowError"))
    }

    /// A reset-block throw under DPOR (the beforeSchedule hook's setup
    /// bracket): the throw becomes the iteration's failed result —
    /// run() completes with the failed setup named in the report —
    /// instead of unwinding the exploration driver and run() itself.
    /// The two single writers of one atomic (the POP test's shape)
    /// explore exactly two schedules: window 0 runs both writers, and
    /// window 1's setup is where the reset throws. The failed result
    /// carries the exploration report (the one schedule explored before
    /// the failing setup); it has no schedule, since that one never ran.
    @TestCase
    func test_dpor_reset_failure_becomes_failed_iteration(): Unit {
        println("Testing DPOR reset failure (failed iteration, run() completes)...")

        let resets = AtomicInt64(0)
        let opRan = AtomicInt64(0)
        let x = AtomicInt64(0)

        // DPOR: `iterations` is the schedule budget; the reset block runs
        // once per explored schedule (beforeSchedule). The two-writer
        // race explores exactly two — the budget stays slack.
        let result = scenario("dpor_reset_failure")
            .mode(DPOR)
            .iterations(1000)
            .consistencyModel(NoValidation)
            .reset {
                // Window 0's setup: clean. Window 1's: the failure.
                if (resets.fetchAdd(1) >= Int64(1)) {
                    throw IllegalArgumentException("dpor reset boom")
                }
            }
            .actorWithOps([
                operation<Int64>("w1") { =>
                    x.store(Int64(1))
                    opRan.fetchAdd(1)
                    0
                }
            ])
            .actorWithOps([
                operation<Int64>("w2") { =>
                    x.store(Int64(2))
                    opRan.fetchAdd(1)
                    0
                }
            ])
            .build()
            .run()

        @Assert(!result.passed)
        // Window 0 ran both writers; window 1 failed pre-actors.
        @Assert(opRan.load() == Int64(2))
        let reportText = result.report().toString()
        println(reportText)
        @Assert(reportText.contains("dpor reset boom"))
        // The exploration report rides along: exactly the one schedule
        // explored before the failing setup.
        @Assert(result.dporReport.isSome())
        @Assert(result.dporReport.getOrThrow().schedulesExplored == 1)
    }

    /// A cycle abort reaching an actor still parked at its REGISTRATION
    /// park: the AB-BA handshake closes the wait-for cycle while the
    /// third actor has never been granted (its op never ran), so the
    /// abort wave must unwind it through the exit path too — the run
    /// completes with the deadlock verdict instead of drainActors
    /// waiting forever on the slot stranded Gated.
    @TestCase
    func test_pct_registration_park_abort(): Unit {
        println("Testing PCT cycle abort with a never-granted actor (registration park)...")

        let m1 = Mutex()
        let m2 = Mutex()
        let mon = Monitor()
        let readyA = AtomicInt64(0)
        let readyB = AtomicInt64(0)
        let thirdRan = AtomicInt64(0)

        let result = scenario("pct_reg_park_abort")
            .mode(PCT)
            .priorityChangePoints(0)
            .iterations(1)
            .pctSeed(20260925u64)
            .actor {
                m1.lock()
                readyA.store(Int64(1))
                mon.lock()
                while (readyB.load() == Int64(0)) {
                    mon.wait() // park until the peer holds m2
                }
                mon.notify()
                mon.unlock()
                m2.lock() // the peer holds m2 → the park closes the cycle
                m2.unlock()
                m1.unlock()
                0
            }
            .actor {
                m2.lock()
                readyB.store(Int64(1))
                mon.lock()
                while (readyA.load() == Int64(0)) {
                    mon.wait() // park until the peer holds m1
                }
                mon.notify()
                mon.unlock()
                m1.lock() // the peer holds m1 → the park closes the cycle
                m1.unlock()
                m2.unlock()
                0
            }
            .actor {
                // The never-granted third actor: it must still be sitting
                // at its registration park when the abort wave arrives.
                thirdRan.fetchAdd(1)
                0
            }
            .build()
            .run()

        // The primary regression pin: with the registration outside the
        // try, this run never completed (the drain waited forever on the
        // Gated slot); with it inside, the abort unwinds the actor
        // through the exit and the run finishes with the deadlock
        // verdict.
        @Assert(!result.passed)
        @Assert(thirdRan.load() == Int64(0))
        @Assert(result.pctSchedule.isSome())
        let schedule = result.pctSchedule.getOrThrow()
        println("Schedule: ${schedule.report()}")
        @Assert(pctIsDeadlocked(schedule))
        @Assert(pctDeadlockCycle(schedule).isSome())
    }
}
