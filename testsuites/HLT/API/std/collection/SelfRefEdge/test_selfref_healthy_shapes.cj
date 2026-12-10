/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

var hashUsesContent = false

class W <: Hashable & Equatable<W> & ToString {
    let inner: ArrayList<W>
    let id: Int64
    init(id: Int64) {
        this.inner = ArrayList<W>()
        this.id = id
    }
    public func hashCode(): Int64 {
        if (hashUsesContent) {
            var h = 17
            for (x in inner) { h = h * 31 + x.hashCode() }
            return h
        }
        return id
    }
    public operator func ==(right: W): Bool {
        if (inner.size != right.inner.size) { return false }
        for (i in 0..inner.size) {
            if (inner[i] != right.inner[i]) { return false }
        }
        return true
    }
    public func toString(): String {
        var sb = "W(id=${id},inner=["
        for (x in inner) {
            sb = sb + x.toString() + ","
        }
        sb = sb + "])"
        return sb
    }
}

@Test
class TestSelfRefHealthyShapes {
    @TestCase
    func identityHashSelfAddHealthy(): Unit {
        hashUsesContent = false
        let hs = HashSet<W>()
        let w = W(1)
        w.inner.add(w)
        let r = hs.add(w)
        @Expect(r, true)
        @Expect(hs.size, 1)
    }

    @TestCase
    func deepNestedChainEqualsHealthy(): Unit {
        hashUsesContent = true
        let root = W(0)
        var cur = root
        for (i in 0..100000) {
            let next = W(i + 1)
            cur.inner.add(next)
            cur = next
        }
        @Expect(root == root, true)
    }

    @TestCase
    func selfIterateHealthy(): Unit {
        hashUsesContent = false
        let a = ArrayList<W>()
        let w = W(1)
        w.inner.add(w)
        a.add(w)
        var cnt = 0
        for (x in a) { cnt += 1 }
        @Expect(cnt, 1)
        @Expect(a.size, 1)
    }
}
