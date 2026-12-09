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
import std.time.*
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

func newScratch(name: String): String {
    let dir = "./hlt_lock_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@When[os == "Windows"]
@Test
class TestFsLock {
    @TestCase
    func ownHandleExternalDeleteAllowed(): Unit {
        let dir = newScratch("own")
        let absDir = canonicalize(dir).toString()
        let fa = "${absDir}\\a.txt"
        File.writeTo(fa, [1, 2, 3])
        let h = File(fa, OpenMode.ReadWrite)
        let rc = executeWithOutput("powershell", ["-NoProfile", "-Command",
            "Remove-Item -Force '" + fa + "'"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)[0]
        let goneAfterExternal = !exists(fa)
        let handleStillWrite = probeUnit { => h.write([7]) }
        h.close()
        let _ = remove(dir, recursive: true)
        @Expect(rc, 0)
        @Expect(goneAfterExternal, true)
        @Expect(handleStillWrite, "NO-THROW")
    }

    @TestCase
    func trulyHeldFileRemoveCorrectlyRefused(): Unit {
        let dir = newScratch("trueheld")
        let absDir = canonicalize(dir).toString()
        let fa = "${absDir}\\a.txt"
        File.writeTo(fa, [1, 2, 3])
        let sen = "${absDir}\\sen.txt"
        let holder = "$f=[System.IO.File]::Open('" + fa + "','Open','ReadWrite','None'); " +
            "Set-Content -Path '" + sen + "' -Value 'o'; " +
            "Start-Sleep -Seconds 6; $f.Close()"
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "start", "/b", "powershell",
            "-NoProfile", "-Command", holder],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Inherit, stdErr: Inherit) }
        let ready = waitSentinelHere(sen, 10000)
        let r = probeUnit { => remove(fa, recursive: false) }
        let alive = exists(fa)
        sleep(Duration.millisecond * 6500)
        let intact = try { File.readFrom(fa) == [1, 2, 3] } catch (e: Exception) { false }
        let _ = remove(dir, recursive: true)
        @Expect(ready, true)
        @Expect(r.contains("FSException"), true)
        @Expect(alive, true)
        @Expect(intact, true)
    }

    @TestCase
    func byteRangeLockReadWriteRespected(): Unit {
        let dir = newScratch("brlock")
        let absDir = canonicalize(dir).toString()
        let fa = "${absDir}\\a.bin"
        var big: Array<Byte> = Array<Byte>(256, repeat: 0)
        for (i in 0..256) { big[i] = UInt8(i % 256) }
        File.writeTo(fa, big)
        let sen = "${absDir}\\sen.txt"
        let holder = "$fs=[IO.File]::Open('" + fa + "','Open','ReadWrite','ReadWrite'); " +
            "$fs.Lock(0,64); " +
            "Set-Content -Path '" + sen + "' -Value 'o'; " +
            "Start-Sleep -Seconds 6; " +
            "$fs.Unlock(0,64); $fs.Close()"
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "start", "/b", "powershell",
            "-NoProfile", "-Command", holder],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Inherit, stdErr: Inherit) }
        let ready = waitSentinelHere(sen, 10000)
        if (!ready) { println("[byteRange-diag] sentinel missing after 10s; dir=" + absDir) }
        let wLocked = probeUnit { => let f = File(fa, OpenMode.ReadWrite); f.seek(SeekPosition.Begin(0)); f.write([9, 9, 9, 9]); f.close() }
        let rLocked = probeUnit { => let f = File(fa, OpenMode.Read); f.seek(SeekPosition.Begin(0)); let b: Array<Byte> = Array<Byte>(4, repeat: 0); let _ = f.read(b); f.close() }
        let wOutside = probeUnit { => let f = File(fa, OpenMode.ReadWrite); f.seek(SeekPosition.Begin(100)); f.write([8]); f.close() }
        sleep(Duration.millisecond * 7000)
        let wAfter = probeUnit { => let f = File(fa, OpenMode.ReadWrite); f.seek(SeekPosition.Begin(0)); f.write([9, 9, 9, 9]); f.close() }
        let _ = remove(dir, recursive: true)
        @Expect(ready, true)
        @Expect(wLocked.contains("FSException"), true)
        @Expect(rLocked.contains("FSException"), true)
        @Expect(wOutside, "NO-THROW")
        @Expect(wAfter, "NO-THROW")
    }
}

func toBytesH(s: String): Array<Byte> {
    let arr = ArrayList<UInt8>()
    for (ch in s) { arr.add(ch) }
    return arr.toArray()
}

func waitSentinelHere(path: String, timeoutMs: Int64): Bool {
    var waited = 0
    while (waited < timeoutMs) {
        if (exists(path)) { return true }
        sleep(Duration.millisecond * 200)
        waited += 200
    }
    return false
}
