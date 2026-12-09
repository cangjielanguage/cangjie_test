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

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

func equalsTester<T>(groups: Array<Array<T>>): String where T <: Equatable<T> & Hashable {
    let fails = ArrayList<String>()
    for (gi in 0..groups.size) {
        for (xi in 0..groups[gi].size) {
            let x = groups[gi][xi]
            if (!(x == x)) { fails.add("R1-reflexive group${gi}[${xi}]") }
            let first = (x == x)
            let second = (x == x)
            if (first != second) { fails.add("R4-consistent group${gi}[${xi}]") }
        }
    }
    for (gi in 0..groups.size) {
        let g = groups[gi]
        for (xi in 0..g.size) {
            for (yi in (xi + 1)..g.size) {
                let fwd = g[xi] == g[yi]
                let rev = g[yi] == g[xi]
                if (!fwd) { fails.add("R2-equal-in-group group${gi}[${xi}]==[${yi}]") }
                if (fwd != rev) { fails.add("R2-symmetric group${gi}[${xi}]vs[${yi}] fwd=${fwd} rev=${rev}") }
            }
        }
        let h0 = g[0].hashCode()
        for (xi in 1..g.size) {
            if (g[xi].hashCode() != h0) { fails.add("R5-hash group${gi}[${xi}] hash=${g[xi].hashCode()} vs ${h0}") }
        }
    }
    for (gi in 0..groups.size) {
        let g = groups[gi]
        if (g.size >= 3) {
            for (xi in 0..(g.size - 2)) {
                if (g[xi] == g[xi + 1] && g[xi + 1] == g[xi + 2] && !(g[xi] == g[xi + 2])) {
                    fails.add("R3-transitive group${gi}[${xi}]→[${xi + 1}]→[${xi + 2}]")
                }
            }
        }
    }
    for (ga in 0..groups.size) {
        for (gb in (ga + 1)..groups.size) {
            for (xa in 0..groups[ga].size) {
                for (xb in 0..groups[gb].size) {
                    let fwd = groups[ga][xa] == groups[gb][xb]
                    let rev = groups[gb][xb] == groups[ga][xa]
                    if (fwd) { fails.add("R6-cross-equal group${ga}[${xa}]==group${gb}[${xb}]") }
                    if (fwd != rev) { fails.add("R6-cross-symmetric group${ga}[${xa}]vs group${gb}[${xb}]") }
                }
            }
        }
    }
    var hashCollisions = 0
    for (ga in 0..groups.size) {
        for (gb in (ga + 1)..groups.size) {
            if (groups[ga][0].hashCode() == groups[gb][0].hashCode()) { hashCollisions++ }
        }
    }
    if (hashCollisions > 0) {
        fails.add("OBS-hash-collision groups=${hashCollisions} (合法——hash 契约不要求组间区分)")
    }
    var out = ""
    for (f in fails) { out += f + "; " }
    return out
}

struct EqGoodT <: Equatable<EqGoodT> & Hashable {
    let v: Int64
    public init(v: Int64) { this.v = v }
    public operator func ==(that: EqGoodT): Bool { return v == that.v }
    public func hashCode(): Int64 { return v }
}

struct EqAsymT <: Equatable<EqAsymT> & Hashable {
    let v: Int64
    public init(v: Int64) { this.v = v }
    public operator func ==(that: EqAsymT): Bool { return v <= that.v }
    public func hashCode(): Int64 { return v }
}

var badHashSeqT: Int64 = 0
struct EqBadHashT <: Equatable<EqBadHashT> & Hashable {
    let v: Int64
    let seq: Int64
    public init(v: Int64) {
        this.v = v
        badHashSeqT += 1
        this.seq = badHashSeqT
    }
    public operator func ==(that: EqBadHashT): Bool { return v == that.v }
    public func hashCode(): Int64 { return v * 1000 + seq }
}

@Test
class TestEqualsTester {
    @TestCase
    func builtinTypes(): Unit {
        @Expect(equalsTester<Int64>([[1, 1], [2], [3, 3]]), "")
        @Expect(equalsTester<String>([["a", "a"], ["b"]]), "")
        @Expect(equalsTester<Option<Int64>>([[Some(1), Some(1)], [Some(2)], [None]]), "")
        @Expect(equalsTester<Duration>([[Duration.second, Duration.second], [Duration.Zero]]), "")
    }

    @TestCase
    func customGoodType(): Unit {
        @Expect(equalsTester<EqGoodT>([[EqGoodT(1), EqGoodT(1)], [EqGoodT(2)]]), "")
    }

    @TestCase
    func brokenTypesCaught(): Unit {
        let asym = equalsTester<EqAsymT>([[EqAsymT(1), EqAsymT(2)]])
        @Expect(asym.contains("R2-symmetric") && asym.contains("R5-hash"), true)
        let badHash = equalsTester<EqBadHashT>([[EqBadHashT(7), EqBadHashT(7)]])
        @Expect(badHash.contains("R5-hash"), true)
    }

    @TestCase
    func crossGroups(): Unit {
        let r = equalsTester<EqGoodT>([[EqGoodT(1)], [EqGoodT(2)], [EqGoodT(3)]])
        @Expect(r == "" || (r.contains("OBS") && !r.contains("R6")), true)
    }
}
