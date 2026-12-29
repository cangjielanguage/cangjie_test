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

import std.env.*
import std.process.*
import std.io.*
import std.fs.*
import std.sync.*
import std.time.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class SvBox {
    var v = ""
    var done = AtomicInt64(0)
}

@Test
class TestIoR27ShareViolationErrmap {
    let victim = "${getTempDirectory().join("cjhunt_hlt_sv_victim.txt")}"
    let marker = "${getTempDirectory().join("cjhunt_hlt_sv_marker.txt")}"
    let ps1 = "${getTempDirectory().join("cjhunt_hlt_sv_holder.ps1")}"

    @BeforeAll
    func setup(): Unit {
        for (p in [victim, marker, ps1]) {
            let _ = removeIfExists(p)
        }
        let w = File(victim, OpenMode.Write)
        w.write("SECRET-PAYLOAD-0123456789".toArray())
        w.close()
    }

    @AfterAll
    func cleanup(): Unit {
        for (p in [victim, marker, ps1]) {
            let _ = removeIfExists(p)
        }
    }

    func openClassify(path: String, mode: String, sec: Int64): String {
        let res = SvBox()
        spawn {
            var s = "UNSET"
            try {
                var f: File
                if (mode == "Read") {
                    f = File(path, OpenMode.Read)
                } else if (mode == "Write") {
                    f = File(path, OpenMode.Write)
                } else if (mode == "Append") {
                    f = File(path, Append)
                } else {
                    f = File(path, OpenMode.ReadWrite)
                }
                s = "OPEN-OK len=${f.length}"
                f.close()
            } catch (e: Exception) {
                s = "OPEN-THROW|${e.message}"
            }
            res.v = s
            res.done.fetchAdd(1)
        }
        let dl = DateTime.now() + Duration.second * sec
        while (res.done.load() == 0 && DateTime.now() < dl) {
            sleep(Duration.millisecond * 50)
        }
        if (res.done.load() == 0) {
            return "HANG"
        }
        return res.v
    }

    func readContent(p: String): String {
        let f = File(p, OpenMode.Read)
        var acc = ArrayList<Byte>()
        while (true) {
            let buf = Array<Byte>(64, repeat: UInt8(0))
            let k = f.read(buf)
            if (k <= 0) { break }
            for (i in 0..k) { acc.add(buf[i]) }
        }
        f.close()
        String.fromUtf8(acc.toArray())
    }

    @TestCase
    func lockedOpenFacesFailFastWithWin32Text(): Unit {
        let ctl = openClassify(victim, "Read", 8)
        @Expect(ctl.startsWith("OPEN-OK"), true)
        @Expect(readContent(victim), "SECRET-PAYLOAD-0123456789")

        let script = "$f = [System.IO.File]::Open('${victim}', 'Open', 'ReadWrite', 'None')\n" +
            "Set-Content -Path '${marker}' -Value 'locked'\n" +
            "Start-Sleep -Seconds 8\n" +
            "$f.Close()\n"
        let pw = File(ps1, OpenMode.Write)
        pw.write(script.toArray())
        pw.close()
        var subOpt: Option<SubProcess> = None
        try {
            subOpt = Some(launch("powershell.exe", ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", ps1],
                stdIn: ProcessRedirect.Discard, stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard))
        } catch (e: Exception) {
            subOpt = None
        }
        if (let None <- subOpt) {
            return
        }
        let dl = DateTime.now() + Duration.second * 20
        var locked = false
        while (DateTime.now() < dl) {
            if (exists(marker)) {
                locked = true
                break
            }
            sleep(Duration.millisecond * 100)
        }
        if (!locked) {
            try {
                (subOpt.getOrThrow()).terminate(force: true)
            } catch (e: Exception) { }
            return
        }

        let rRead = openClassify(victim, "Read", 6)
        @Expect(rRead.startsWith("OPEN-THROW"), true)
        @Expect(rRead.contains("used by another process"), true)
        let rWrite = openClassify(victim, "Write", 6)
        @Expect(rWrite.startsWith("OPEN-THROW"), true)
        let rAppend = openClassify(victim, "Append", 6)
        @Expect(rAppend.startsWith("OPEN-THROW"), true)
        let rRW = openClassify(victim, "ReadWrite", 6)
        @Expect(rRW.startsWith("OPEN-THROW"), true)

        var rmThrew = false
        var rmMsg = ""
        try {
            let _ = remove(victim)
        } catch (e: Exception) {
            rmThrew = true
            rmMsg = e.message
        }
        @Expect(rmThrew, true)
        @Expect(rmMsg.contains("used by another process"), true)
        var rnThrew = false
        try {
            rename(victim, to: "${getTempDirectory().join("cjhunt_hlt_sv_moved.txt")}")
        } catch (e: Exception) {
            rnThrew = true
        }
        @Expect(rnThrew, true)

        try {
            (subOpt.getOrThrow()).terminate(force: true)
        } catch (e: Exception) { }
        sleep(Duration.millisecond * 500)

        let post = openClassify(victim, "Read", 8)
        @Expect(post.startsWith("OPEN-OK"), true)
        @Expect(readContent(victim), "SECRET-PAYLOAD-0123456789")
    }
}
