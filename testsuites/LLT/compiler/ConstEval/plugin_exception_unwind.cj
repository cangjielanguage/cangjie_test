// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: sourceFile/exception_unwind_plugin.cj
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager exception_unwind_plugin.cj --output-type=dylib -o libexception_unwind.%dylib_suffix
// EXEC: %set_stdx_path %compiler %cmp_opt -O0 -Woff unused --fno-chir-function-inlining %f --plugin=./libexception_unwind.%dylib_suffix -o unwind_o0
// RUN-EXEC: %run unwind_o0
// EXEC: %set_stdx_path %compiler %cmp_opt -O2 -Woff unused --fno-chir-function-inlining %f --plugin=./libexception_unwind.%dylib_suffix -o unwind_o2
// RUN-EXEC: %run unwind_o2

// The plugin makes only these test helpers const and removes the non-const
// exception constructor call. All throw/catch/rethrow control flow comes from
// source. Ordinary source-level built-in exceptions still fail const evaluation.
class ProbeException <: Exception {
    public var payload: Int64
    public init(value: Int64) { payload = value }
}

func makeProbe(value: Int64): ProbeException { ProbeException(value) }

func injectedLeaf(value: Int64): Int64 {
    var local = value + 900
    throw makeProbe(local - 900)
}

func injectedMiddle(value: Int64): Int64 {
    var local = value + 800
    injectedLeaf(value) + local
}

func injectedLocal(value: Int64): Int64 {
    try { throw makeProbe(value) } catch (e: ProbeException) { e.payload + 1 }
}

func injectedUnwind(value: Int64): Int64 {
    var local = value + 17
    try { 100 + injectedMiddle(value) + local } catch (e: ProbeException) { 100 + e.payload + local }
}

func injectedRethrow(value: Int64): Int64 {
    try { injectedLeaf(value) } catch (e: ProbeException) { throw e }
}

func injectedOuter(value: Int64): Int64 {
    try { injectedRethrow(value) } catch (e: Exception) {
        if (let Some(probe) <- (e as ProbeException)) { probe.payload + 2 } else { -1 }
    }
}

func injectedRecovery(value: Int64): Int64 {
    var local = value + 7
    local
}

func injectedRecover(value: Int64): Int64 {
    var local = value + 17
    try { injectedLeaf(value) } catch (e: ProbeException) { injectedRecovery(e.payload) + local }
}

func injectedNormal(value: Int64): Int64 {
    try { injectedRecovery(value) } catch (_: ProbeException) { -1 }
}

const func evaluateLocal(value: Int64): Int64 { value }
const func evaluateUnwind(value: Int64): Int64 { value }
const func evaluateOuter(value: Int64): Int64 { value }
const func evaluateRecover(value: Int64): Int64 { value }
const func evaluateNormal(value: Int64): Int64 { value }

const LOCAL = evaluateLocal(42)
const UNWIND = evaluateUnwind(42)
const RETHROW = evaluateOuter(42)
const RECOVER = evaluateRecover(42)
const NORMAL = evaluateNormal(42)
// Independent evaluations also catch stale interpreter state between initializers.
const LOCAL_AGAIN = evaluateLocal(5)
const UNWIND_AGAIN = evaluateUnwind(5)
const RETHROW_AGAIN = evaluateOuter(5)
const RECOVER_AGAIN = evaluateRecover(5)
const NORMAL_AGAIN = evaluateNormal(5)

main(): Int64 {
    if (LOCAL != 43 || UNWIND != 201 || RETHROW != 44 || RECOVER != 108 || NORMAL != 49) { return 1 }
    if (LOCAL_AGAIN != 6 || UNWIND_AGAIN != 127 || RETHROW_AGAIN != 7 ||
        RECOVER_AGAIN != 34 || NORMAL_AGAIN != 12) { return 2 }
    return 0
}
