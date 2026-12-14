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

import std.fs.*
import std.io.*
import std.process.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func toBytes(s: String): Array<Byte> {
    let arr = ArrayList<UInt8>()
    for (ch in s) {
        arr.add(ch)
    }
    return arr.toArray()
}

@Test
class TestFsSurrogateName {
    @TestCase
    func surrogateNameFamilyConsistent(): Unit {
        let holder = "./hlt_surrogate_holder.py"
        let py = "import ctypes, os, shutil, sys\n" +
            "d = os.path.abspath('./hlt_surr_scratch')\n" +
            "shutil.rmtree(d, ignore_errors=True)\n" +
            "os.makedirs(d)\n" +
            "k = ctypes.windll.kernel32\n" +
            "GENERIC_WRITE = 0x40000000\n" +
            "CREATE_NEW = 1\n" +
            "INVALID = ctypes.c_void_p(-1).value\n" +
            "k.CreateFileW.restype = ctypes.c_void_p\n" +
            "h = k.CreateFileW(os.path.join(d, 'sur\\ud800rogate.txt'), GENERIC_WRITE, 0, None, CREATE_NEW, 0, None)\n" +
            "if h == INVALID or h is None:\n" +
            "    sys.exit(3)\n" +
            "k.CloseHandle(h)\n" +
            "h2 = k.CreateFileW(os.path.join(d, 'normal.txt'), GENERIC_WRITE, 0, None, CREATE_NEW, 0, None)\n" +
            "if h2 == INVALID or h2 is None:\n" +
            "    sys.exit(3)\n" +
            "k.CloseHandle(h2)\n"
        File.writeTo(holder, toBytes(py))
        let setup = executeWithOutput("python", [holder],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let _ = removeIfExists(holder)
        if (setup[0] != 0) {
            @Expect(setup[0], 0)
            let _ = removeIfExists("./hlt_surr_scratch", recursive: true)
            return
        }
        let dir = "./hlt_surr_scratch"
        let es = Directory.readFrom(dir)
        var corrupted = false
        for (e in es) {
            if (e.name.contains("\u{FFFD}")) { corrupted = true }
        }
        var unaddressable = true
        if (corrupted) {
            if (exists("${dir}/sur\u{FFFD}rogate.txt")) { unaddressable = false }
        }
        let cp = probeUnit { => copy(dir, to: "${dir}2", overwrite: true) }
        var partialCopy = false
        if (cp.contains("FSException")) {
            let n = Directory.readFrom("${dir}2").size
            if (n >= 1) { partialCopy = true }
        }
        let _ = removeIfExists("${dir}2", recursive: true)
        let _ = removeIfExists(dir, recursive: true)
        @Expect(corrupted, false)
        @Expect(unaddressable, false)
        @Expect(partialCopy, false)
    }
}
