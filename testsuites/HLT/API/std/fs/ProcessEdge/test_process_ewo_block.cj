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
    let dir = "./hlt_proc_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

func toBytes(s: String): Array<Byte> {
    let arr = ArrayList<UInt8>()
    for (ch in s) { arr.add(ch) }
    return arr.toArray()
}

func writeHolder(dir: String): String {
    let p = "${dir}/holder.py"
    File.writeTo(p, toBytes(
        "import sys,time\n" +
        "sen=sys.argv[1]\n" +
        "open(sen,\"w\").write(\"o\")\n" +
        "for i in range(8):\n" +
        "    time.sleep(1)\n" +
        "    open(sen+\".hb\"+str(i),\"w\").write(\"x\")\n"))
    return canonicalize(p).toString()
}

func countHeartbeats(sen: String): Int64 {
    var hb = 0
    while (exists("${sen}.hb${hb}")) { hb += 1 }
    return hb
}

func waitSentinel(path: String, timeoutMs: Int64): Bool {
    var waited = 0
    while (waited < timeoutMs) {
        if (exists(path)) { return true }
        sleep(Duration.millisecond * 200)
        waited += 200
    }
    return false
}

@Test
class TestProcessEwo {
    @TestCase
    func ewoBlocksOnStartBGrandchild(): Unit {
        let dir = newScratch("block")
        let holderAbs = writeHolder(dir)
        let sen = "${dir}/sen.txt"
        let t0 = DateTime.now()
        let r = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "start", "/b", "python",
            holderAbs, sen],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let elapsed = (DateTime.now() - t0).toMilliseconds()
        let ready = waitSentinel(sen, 10000)
        let hb = countHeartbeats(sen)
        sleep(Duration.millisecond * 9500)
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(ready, true)
        @Expect(elapsed < 5000, true)
        @Expect(hb < 4, true)
    }

    @TestCase
    func ewoInheritDetachesGrandchild(): Unit {
        let dir = newScratch("inherit")
        let holderAbs = writeHolder(dir)
        let sen = "${dir}/sen.txt"
        let t0 = DateTime.now()
        let r = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "start", "/b", "python",
            holderAbs, sen],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Inherit, stdErr: Inherit) }
        let elapsed = (DateTime.now() - t0).toMilliseconds()
        let ready = waitSentinel(sen, 10000)
        sleep(Duration.millisecond * 2500)
        let hb = countHeartbeats(sen)
        sleep(Duration.millisecond * 9500)
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(ready, true)
        @Expect(elapsed < 5000, true)
        @Expect(hb >= 1 && hb <= 6, true)
    }

    @TestCase
    func ewoArgRoundTripQuoting(): Unit {
        let dir = newScratch("argq")
        File.writeTo("${dir}/echo_args.py", toBytes(
            "import sys\n" +
            "sys.stdout.write(\"|\".join(sys.argv[1:]))\n"))
        let pyAbs = canonicalize("${dir}/echo_args.py").toString()
        let r = executeWithOutput("python", ["-c", "import sys,runpy;sys.argv=['x']+sys.argv[1:];exec(open(sys.argv[1]).read())", pyAbs,
            "a b", "c\"d", "e"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let out = try { String.fromUtf8(r[1]) } catch (e: Exception) { "??decode??" }
        let _ = remove(dir, recursive: true)
        @Expect(r[0], 0)
        @Expect(out.contains("a b"), true)
        @Expect(out.contains("|e"), true)
        @Expect(out.contains("c\"d"), true)
    }
}
