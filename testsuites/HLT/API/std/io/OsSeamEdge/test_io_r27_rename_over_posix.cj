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

import std.io.*
import std.fs.*
import std.env.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestIoR27RenameOverPosix {
    let v: String = "${getTempDirectory().join("cjhunt_hlt_ro_victim.txt")}"
    let o: String = "${getTempDirectory().join("cjhunt_hlt_ro_other.txt")}"

    @BeforeAll
    func setup(): Unit {
        let _ = removeIfExists(v)
        let _ = removeIfExists(o)
    }

    @AfterAll
    func cleanup(): Unit {
        let _ = removeIfExists(v)
        let _ = removeIfExists(o)
    }

    func seed(path: String, content: String): Unit {
        let w = File(path, OpenMode.Write)
        w.write(content.toArray())
        w.close()
    }

    @TestCase
    func renameDefaultRefusesOverwrite(): Unit {
        seed(v, "OLD-DATA-0001")
        seed(o, "NEW-DATA-0002")
        var threw = false
        var msg = ""
        try {
            rename(o, to: v)
        } catch (e: Exception) {
            threw = true
            msg = e.message
        }
        @Expect(threw, true)
        @Expect(msg.contains("overwrite"), true)
    }

    @TestCase
    func renameOverRwHandleOldInodeKept(): Unit {
        seed(v, "OLD-DATA-0001")
        seed(o, "NEW-DATA-0002")
        let a = File(v, OpenMode.ReadWrite)
        let ren = a.seek(SeekPosition.Begin(0))
        @Expect(ren, 0)
        var renameThrew = false
        try {
            rename(o, to: v, overwrite: true)
        } catch (e: Exception) {
            renameThrew = true
        }
        @Expect(renameThrew, false)
        let _ = a.seek(SeekPosition.Begin(0))
        let b = Array<Byte>(1, repeat: UInt8(0))
        let k = a.read(b)
        @Expect(k, 1)
        @Expect(b[0], UInt8(79))
        var writeThrew = false
        try {
            a.write("Z".toArray())
        } catch (e: Exception) {
            writeThrew = true
        }
        @Expect(writeThrew, false)
        a.close()
        let fr = File(v, OpenMode.Read)
        let b2 = Array<Byte>(1, repeat: UInt8(0))
        let k2 = fr.read(b2)
        @Expect(k2, 1)
        @Expect(b2[0], UInt8(78))
        fr.close()
    }

    @TestCase
    func renameOverReadOnlyHandleOldInodeKept(): Unit {
        seed(v, "OLD-DATA-0003")
        seed(o, "NEW-DATA-0004")
        let a = File(v, OpenMode.Read)
        var renameThrew = false
        try {
            rename(o, to: v, overwrite: true)
        } catch (e: Exception) {
            renameThrew = true
        }
        @Expect(renameThrew, false)
        let _ = a.seek(SeekPosition.Begin(0))
        let b = Array<Byte>(1, repeat: UInt8(0))
        let k = a.read(b)
        @Expect(k, 1)
        @Expect(b[0], UInt8(79))
        a.close()
    }

    @TestCase
    func removeWhileOpenThenRecreateOldHandleIntact(): Unit {
        seed(v, "VICTIM-0005")
        let a = File(v, OpenMode.Read)
        var removeThrew = false
        try {
            let _ = remove(v)
        } catch (e: Exception) {
            removeThrew = true
        }
        @Expect(removeThrew, false)
        @Expect(exists(v), false)
        var recreateThrew = false
        try {
            let nf = File(v, OpenMode.Write)
            nf.write("REBORN-0006".toArray())
            nf.close()
        } catch (e: Exception) {
            recreateThrew = true
        }
        @Expect(recreateThrew, false)
        @Expect(a.length, 11)
        a.close()
    }
}
