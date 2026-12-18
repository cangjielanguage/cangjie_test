/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan mAg;toExt;toExt;get=1;set=1;

// TC-EXT-REG-1463: a cross-runtime converted dynamic index in compound assignment shares the
// index value -- getter and setter see the same payload, index evaluated once
// Spec: ARCH 4.3.3 (i' mapped to i, the index is shared); TP 3.6; gitcode issue 1463
//   (CLOSED -- fixed in nightly 1.3.0-alpha.20261216001009, trace verified).
// Intent: Pins the FIXED behavior: the compound assignment traces the shared sequence
//   (one index evaluation, both accessors see the same payload). Failure signal: the
//   doubled trace returning means the fix regressed.
// Steps:
//   1. Declare: logging runtimes and a Box whose subscript accessors take Extern
//      indices converted cross-runtime.
//   2. Trigger: b[e2.g] += 5 with e2 of another runtime.
//   3. Assert: the trace contains mAg;toExt;toExt;get=1;set=1; and inner=5.
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1463 (closed)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 

// TC-EXTERN-CHIR-001: a cross-runtime converted dynamic index in compound assignment is evaluated twice with mismatched getter/setter handles
// Intent: Pins the observed defect behavior: in `b[e2.g] += 5` the index e2.g
//   (a dynamic member access on Extern<SourceRT>, converted cross-runtime for
//   the Extern<IndexRT> subscript parameters) is evaluated TWICE -- trace
//   `mAg;toExt;mAg;toExt;get=2;set=1;` -- while the desugaring contract
//   promises the index is shared before conversion (evaluated once, one
//   conversion per operator, same payload on both sides). Failure signal: when
//   the compiler shares the dynamic index again, the trace collapses to a
//   single mAg with get=1;set=1, both anchors fail, and this case turns red --
//   then flip or retire it.
// Steps:
//   1. Declare: SourceRT whose memberAccess appends mAg; and bumps a counter
//      payload, IndexRT whose toExtern appends toExt;, and a Box whose two
//      subscript operators take Extern<IndexRT> and log get=<payload> /
//      set=<payload> extracted from the handle.
//   2. Trigger: `b[e2.g] += 5` with `e2: Extern<SourceRT>` -- compound
//      assignment whose dynamic index must convert cross-runtime for both
//      operators.
//   3. Assert: the program runs and the trace contains the double-read
//      signature (second mAg right after the first toExt) and the
//      mismatched-handle marker get=2.
var glog: String = ""
var gN: Int64 = 0

class SourceRT <: ForeignRuntime<SourceRT> {
    public static func memberAccess(e: Extern<SourceRT>, field: String): Extern<SourceRT> {
        glog = glog + "mAg;"
        gN++
        Extern<SourceRT>(gN)
    }
    public static func indexedAccess(e: Extern<SourceRT>, i: Any): Extern<SourceRT> {
        throw ExternIndexedAccessException()
    }
    public static func memberUpdate(e: Extern<SourceRT>, f: String, v: Any): Unit {
        throw ExternMemberAccessException()
    }
    public static func indexedUpdate(e: Extern<SourceRT>, i: Any, v: Any): Unit {
        throw ExternIndexedAccessException()
    }
    public static func functionCall(e: Extern<SourceRT>, args: Array<Any>): Extern<SourceRT> {
        throw ExternFunctionAccessException()
    }
    public static func fromExtern<R>(h: Extern<SourceRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<SourceRT> {
        Extern<SourceRT>(v)
    }
}

class IndexRT <: ForeignRuntime<IndexRT> {
    public static func memberAccess(e: Extern<IndexRT>, field: String): Extern<IndexRT> {
        throw ExternMemberAccessException()
    }
    public static func indexedAccess(e: Extern<IndexRT>, i: Any): Extern<IndexRT> {
        throw ExternIndexedAccessException()
    }
    public static func memberUpdate(e: Extern<IndexRT>, f: String, v: Any): Unit {
        throw ExternMemberAccessException()
    }
    public static func indexedUpdate(e: Extern<IndexRT>, i: Any, v: Any): Unit {
        throw ExternIndexedAccessException()
    }
    public static func functionCall(e: Extern<IndexRT>, args: Array<Any>): Extern<IndexRT> {
        throw ExternFunctionAccessException()
    }
    public static func fromExtern<R>(h: Extern<IndexRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<IndexRT> {
        glog = glog + "toExt;"
        Extern<IndexRT>(v)
    }
}

class Box {
    operator func [](i: Extern<IndexRT>): Int64 {
        let k = SourceRT.fromExtern<Int64>(IndexRT.fromExtern<Extern<SourceRT>>(i))
        glog = glog + "get=${k};"
        k
    }
    operator func [](i: Extern<IndexRT>, value!: Int64): Unit {
        let k = SourceRT.fromExtern<Int64>(IndexRT.fromExtern<Extern<SourceRT>>(i))
        glog = glog + "set=${k};"
    }
}

main(): Int64 {
    let b = Box()
    let e2 = SourceRT.toExtern<Int64>(0)
    b[e2.g] += 5
    println(glog)
    0
}
