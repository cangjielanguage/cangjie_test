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

class LyingColl <: Collection<Int64> {
    let items: ArrayList<Int64>
    let declaredSize: Int64
    init(items: ArrayList<Int64>, declaredSize: Int64) {
        this.items = items
        this.declaredSize = declaredSize
    }
    public prop size: Int64 {
        get() { declaredSize }
    }
    public func isEmpty(): Bool {
        declaredSize == 0
    }
    public func toArray(): Array<Int64> {
        items.toArray()
    }
    public func iterator(): Iterator<Int64> {
        LyingIter(items.toArray())
    }
}

class LyingIter <: Iterator<Int64> {
    let arr: Array<Int64>
    var pos: Int64 = 0
    init(arr: Array<Int64>) {
        this.arr = arr
    }
    public func next(): Option<Int64> {
        if (pos >= arr.size) {
            return None
        }
        let v = arr[pos]
        pos += 1
        return Some(v)
    }
}

@Test
class TestMessageAuditMatrix {
    @TestCase
    func messageAuditMatrix(): Unit {
        let al = ArrayList<Int64>([1, 2, 3])
        var m1 = ""
        try {
            let _ = al[5]
        } catch (e: IndexOutOfBoundsException) {
            m1 = e.message
        }
        @Expect(m1.contains("Invalid index '5'"), true)
        @Expect(m1.contains("size is '3'"), true)
        var m2 = ""
        try {
            al[5] = 9
        } catch (e: IndexOutOfBoundsException) {
            m2 = e.message
        }
        @Expect(m2.contains("Invalid index '5'"), true)
        @Expect(m2.contains("expected 0 to '3'"), true)
        var m4 = ""
        try {
            let _ = al.remove(at: 5)
        } catch (e: IndexOutOfBoundsException) {
            m4 = e.message
        }
        @Expect(m4.contains("size is '3'"), true)
        var m5 = ""
        try {
            al.remove(2..9)
        } catch (e: IndexOutOfBoundsException) {
            m5 = e.message
        }
        @Expect(m5.contains("Invalid range"), true)
        @Expect(m5.contains("start '2'"), true)
        @Expect(m5.contains("size '3'"), true)
        let al7 = ArrayList<Int64>()
        for (i in 0..3) {
            al7.add(i)
        }
        var m7 = "UNSET"
        try {
            for (x in al7) {
                al7.add(9)
            }
        } catch (e: ConcurrentModificationException) {
            m7 = e.message
        }
        @Expect(m7, "")
        let hm = HashMap<Int64, Int64>()
        for (i in 0..3) {
            hm.add(i, i)
        }
        var m8 = "UNSET"
        try {
            for (kv in hm) {
                hm.add(9, 9)
            }
        } catch (e: ConcurrentModificationException) {
            m8 = e.message
        }
        @Expect(m8, "")
        let tm = TreeMap<Int64, Int64>()
        for (i in 0..3) {
            tm.add(i, i)
        }
        var m10 = "UNSET"
        try {
            for (kv in tm) {
                tm.add(9, 9)
            }
        } catch (e: ConcurrentModificationException) {
            m10 = e.message
        }
        @Expect(m10, "")
        let ll = LinkedList<Int64>()
        for (i in 0..3) {
            ll.addLast(i)
        }
        var m11 = "UNSET"
        try {
            for (x in ll) {
                ll.addLast(9)
            }
        } catch (e: ConcurrentModificationException) {
            m11 = e.message
        }
        @Expect(m11, "")
        let items = ArrayList<Int64>()
        for (i in 0..10) {
            items.add(i)
        }
        var m14 = ""
        try {
            let _ = HashSet<Int64>(LyingColl(items, 3))
        } catch (e: IndexOutOfBoundsException) {
            m14 = e.message
        }
        @Expect(m14.contains("Index out of bounds"), true)
        @Expect(m14.contains("index is '3'"), true)
    }


    @TestCase
    func entryViewExternalDeleteCmeMessageEmpty(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(1, 1)
        let v = hm.entryView(1)
        var msg = "UNSET"
        try {
            let _ = hm.remove(1)
            let _ = v.value
        } catch (e: ConcurrentModificationException) {
            msg = e.message
        }
        @Expect(msg, "")
    }
    @TestCase
    func hashMapIteratorRemoveBeforeNextSilent(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(1, 1)
        let it = hm.iterator()
        let m = it.remove()
        @Expect(m.isNone(), true)
        @Expect(hm.size, 1)
    }

    @TestCase
    func silentPathsRemainSilent(): Unit {
        let al = ArrayList<Int64>([1, 2, 3])
        al.remove(5..2)
        @Expect(al.size, 3)
        let empty = ArrayList<Int64>()
        let r = empty.intersperse(99)
        @Expect(r.size >= 0, true)
    }
}
