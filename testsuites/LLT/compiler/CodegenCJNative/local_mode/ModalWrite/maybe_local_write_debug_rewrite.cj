// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// [Regression guard]: with -g, ReplaceFunction rewrites a struct mut call into
// "temporary this copy + with-TI wrapper + write-back". The write-back stores a
// demode heap reference into a local-region object, so it must use the
// maybe-local aggregate write barrier to let the runtime register the
// local-to-heap edge. With the plain aggregate barrier the heap object is not
// seen as reachable by GC and is finalized early after gc() (issue #1513).
// The case also checks that the debug-info rewrite keeps local object lifetimes
// intact.

// LEVEL: 0
// EXEC: %compiler %local %cmp_opt %enableCompileDebug -O0 %disableFuncInlining %disableAPC %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan d=123, before=0, after=0, magic=987654

import std.runtime.*

var finCount: Int64 = 0

class Target {
    public var magic: Int64
    public init(m: Int64) { this.magic = m }
    ~init() {
        if (this.magic == 987654) {
            finCount += 1
        }
    }
}

struct Holder<T> {
    public var pad: Int64 = 123
    public demode var t: ?T = None
    public exclave init(this @ local!) {}
    public mut func setTarget(this @ local?, x: T): Unit {
        this.t = Some(x)
    }
}

class Outer {
    public var h: Holder<Target>
    public exclave init(this @ local!, h: Holder<Target> @ local!) {
        this.h = h
    }
}

func callMutNonExclave(o: Outer @ local?): Int64 {
    let dummy = Holder<Target>() @ local!
    o.h.setTarget(Target(987654))
    return dummy.pad
}

func gcAndWait(): Unit {
    gc(heavy: true)
    for (_ in 0..10) {
        if (finCount > 0) {
            break
        }
        sleep(Duration.millisecond * 30)
    }
}

main() {
    let o = Outer(Holder<Target>() @ local!) @ local!
    let d = callMutNonExclave(o)
    let before = finCount
    gcAndWait()
    let after = finCount
    let m = match (o.h.t) {
        case Some(v) => v.magic
        case None => -1
    }
    println("d=${d}, before=${before}, after=${after}, magic=${m}")
}
