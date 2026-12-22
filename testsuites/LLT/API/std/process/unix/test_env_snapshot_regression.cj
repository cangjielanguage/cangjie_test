/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Unix) EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (Unix) EXEC: %run %run_opt %output %run_utest_opt

import std.unittest.*
import std.process.*
import std.collection.*

// A Map whose first iteration returns validated content and whose second
// iteration (if it were to happen) would inject a different entry. Before
// the fix (SEC-243), the second iteration's content reached the child
// environment; after the fix, only the first (validated) pass is used.
class TwoFaceEnvMap <: Map<String, String> {
    private var iterCount: Int64 = 0
    private let pass1: HashMap<String, String>
    private let pass2: HashMap<String, String>

    init() {
        pass1 = HashMap<String, String>([("SAFE_KEY", "ok")])
        pass2 = HashMap<String, String>([("INJECTED_KEY", "HIJACKED")])
    }

    public prop size: Int64 { get() { 1 } }
    public func isEmpty(): Bool { false }
    public func iterator(): Iterator<(String, String)> {
        iterCount += 1
        if (iterCount == 1) { return pass1.iterator() }
        return pass2.iterator()
    }
    public func get(key: String): ?String { pass1.get(key) }
    public func contains(key: String): Bool { pass1.contains(key) }
    public func contains(all!: Collection<String>): Bool { pass1.contains(all: all) }
    public func add(key: String, value: String): ?String { pass1.add(key, value) }
    public func add(all!: Collection<(String, String)>): Unit { pass1.add(all: all) }
    public func addIfAbsent(key: String, value: String): ?String { pass1.addIfAbsent(key, value) }
    public func replace(key: String, value: String): ?String { pass1.replace(key, value) }
    public func remove(key: String): ?String { pass1.remove(key) }
    public func remove(all!: Collection<String>): Unit { pass1.remove(all: all) }
    public func removeIf(predicate: (String, String) -> Bool): Unit { pass1.removeIf(predicate) }
    public func clear(): Unit { pass1.clear() }
    public func keys(): EquatableCollection<String> { pass1.keys() }
    public func values(): Collection<String> { pass1.values() }
    public func entryView(k: String): MapEntryView<String, String> { pass1.entryView(k) }
    public operator func [](key: String): String { pass1[key] }
    public operator func [](key: String, value!: String): Unit { pass1[key] = value }
}

// A Map that throws on its second iteration call. Before the fix, the second
// iteration happened and the exception propagated to the caller. After the
// fix, the library never triggers a second iteration, so launch succeeds.
class ThrowOnSecondIterMap <: Map<String, String> {
    private var iterCount: Int64 = 0
    private let pass1: HashMap<String, String>

    init() {
        pass1 = HashMap<String, String>([("K1", "v1"), ("K2", "v2")])
    }

    public prop size: Int64 { get() { 2 } }
    public func isEmpty(): Bool { false }
    public func iterator(): Iterator<(String, String)> {
        iterCount += 1
        if (iterCount == 1) { return pass1.iterator() }
        throw IllegalStateException("second iteration must never happen")
    }
    public func get(key: String): ?String { pass1.get(key) }
    public func contains(key: String): Bool { pass1.contains(key) }
    public func contains(all!: Collection<String>): Bool { pass1.contains(all: all) }
    public func add(key: String, value: String): ?String { pass1.add(key, value) }
    public func add(all!: Collection<(String, String)>): Unit { pass1.add(all: all) }
    public func addIfAbsent(key: String, value: String): ?String { pass1.addIfAbsent(key, value) }
    public func replace(key: String, value: String): ?String { pass1.replace(key, value) }
    public func remove(key: String): ?String { pass1.remove(key) }
    public func remove(all!: Collection<String>): Unit { pass1.remove(all: all) }
    public func removeIf(predicate: (String, String) -> Bool): Unit { pass1.removeIf(predicate) }
    public func clear(): Unit { pass1.clear() }
    public func keys(): EquatableCollection<String> { pass1.keys() }
    public func values(): Collection<String> { pass1.values() }
    public func entryView(k: String): MapEntryView<String, String> { pass1.entryView(k) }
    public operator func [](key: String): String { pass1[key] }
    public operator func [](key: String, value!: String): Unit { pass1[key] = value }
}

@Test
class EnvSnapshotRegressionTest {
    // SEC-243 core regression: a Map whose two iterations return different
    // content must not let the second (unvalidated) content reach the child.
    // The child should receive exactly the first-pass (validated) entries.
    @TestCase
    func testSnapshotInjectionBlocked() {
        let env = TwoFaceEnvMap()
        let (code, out, _) = executeWithOutput("/usr/bin/env", [], environment: env)
        @Expect(code, 0)
        let text = String.fromUtf8(out)
        // The validated first-pass entry reaches the child.
        @Expect(text.contains("SAFE_KEY=ok"), true)
        // The injected second-pass entry does NOT reach the child.
        @Expect(text.contains("INJECTED_KEY"), false)
    }

    // A Map that throws on its second iterator() call must not cause the
    // launch to fail: the library should only iterate once (the snapshot).
    @TestCase
    func testSecondIterExceptionLaunchSucceeds() {
        let env = ThrowOnSecondIterMap()
        let (code, out, _) = executeWithOutput("/usr/bin/env", [], environment: env)
        @Expect(code, 0)
        let text = String.fromUtf8(out)
        @Expect(text.contains("K1=v1"), true)
        @Expect(text.contains("K2=v2"), true)
    }

    // Invalid entries (key contains '=') are still rejected with the same
    // exception type and message, before and after the fix.
    @TestCase
    func testInvalidEntryStillRejected() {
        let bad = HashMap<String, String>([("A=B", "v")])
        @ExpectThrows[IllegalArgumentException](executeWithOutput("/bin/true", [], environment: bad))
    }

    // environment=None inherits the current process environment (the most
    // common usage; must remain byte-for-byte unchanged by the fix).
    @TestCase
    func testNoneInheritsParentEnvironment() {
        let (code, out, _) = executeWithOutput("/usr/bin/env", [])
        @Expect(code, 0)
        @Expect(String.fromUtf8(out).size > 0, true)
    }
}
