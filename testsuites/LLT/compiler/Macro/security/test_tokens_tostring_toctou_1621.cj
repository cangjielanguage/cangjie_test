// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.expect.out
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for cangjie_compiler issue 1943 (Issue Hub entry #1621):
// Tokens.toString() used to allocate the native space flag from one size
// snapshot while the render loop was bounded by the live this.size; with
// Tokens mutated through the public append/remove APIs that desync caused a
// native heap out-of-bounds access (TOCTOU). The empty/single fast paths
// also re-read the live size after snapshotting, so a concurrent shrink to
// 0/1 could still reach the native buffers. The fixed version derives every
// bound from one immutable snapshot and re-dispatches the fast paths on the
// snapshot size; a concurrent mutation may only surface as a catchable
// IndexOutOfBoundsException, never a native crash.

import std.ast.*
import std.sync.*

func seed(n: Int64): Tokens {
    let tks = Tokens()
    for (i in 0..n) {
        tks.append(Token(TokenKind.IDENTIFIER, "name${i}"))
        tks.append(Token(TokenKind.NL, "\n"))
    }
    return tks
}

// Render under concurrent mutation. On the fixed version a desync can only
// surface as a catchable IndexOutOfBoundsException; any other exception or a
// native crash escapes the loop and fails the guard via the expect diff.
func renderUnderMutation(tks: Tokens, rounds: Int64): Int64 {
    var rendered = 0
    for (_ in 0..rounds) {
        try {
            let _ = tks.toString()
            rendered += 1
        } catch (e: IndexOutOfBoundsException) {
            // acceptable: the snapshot raced with a concurrent resize
        }
    }
    return rendered
}

main(): Int64 {
    // 1) multi-token oscillation: the live size runs up to 8 tokens ahead of
    //    or behind the snapshot, amplifying the original defect far beyond a
    //    single byte past the allocation.
    for (_ in 0..10) {
        let tks = seed(64)
        let done = AtomicBool(false)
        let mutator = spawn {
            while (!done.load()) {
                for (_ in 0..8) {
                    tks.append(Token(TokenKind.IDENTIFIER, "x"))
                }
                for (_ in 0..8) {
                    if (tks.size > 0) {
                        tks.remove(tks.size - 1)
                    }
                }
            }
        }
        let _ = renderUnderMutation(tks, 100)
        done.store(true)
        mutator.get()
    }

    // 2) concurrent shrink to 0/1: repeatedly crosses the empty and
    //    single-token fast paths, which must be re-dispatched on the
    //    snapshot size instead of the live size.
    for (_ in 0..10) {
        let tks = seed(32)
        let done = AtomicBool(false)
        let mutator = spawn {
            while (!done.load()) {
                if (tks.size > 1) {
                    tks.remove(tks.size - 1)
                } else {
                    tks.append(Token(TokenKind.IDENTIFIER, "y"))
                }
            }
        }
        let _ = renderUnderMutation(tks, 100)
        done.store(true)
        mutator.get()
    }

    // 3) ConcatTokens: append mutates rightChild/cachedSize in place and
    //    grows the live size ahead of the snapshot through a different
    //    storage path than the base ArrayList.
    for (_ in 0..5) {
        let cts = seed(16).concat(seed(16))
        let done = AtomicBool(false)
        let mutator = spawn {
            while (!done.load()) {
                if (cts.size < 512) {
                    cts.append(Token(TokenKind.IDENTIFIER, "z"))
                }
            }
        }
        let _ = renderUnderMutation(cts, 50)
        done.store(true)
        mutator.get()
    }

    println("SECURITY-OK")
    return 0
}
