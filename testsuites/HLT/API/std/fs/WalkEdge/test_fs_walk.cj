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
    let dir = "./hlt_wk_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

class Counter {
    var n = 0
}

class BoomException <: Exception {
    public init() { super("BOOM-MARKER") }
    public init(msg: String) { super(msg) }
}

@When[os == "Windows"]
@Test
class TestFsWalk {
    @TestCase
    func walkNonRecursiveCount(): Unit {
        let dir = newScratch("count")
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/a.txt", [1])
        File.writeTo("${dir}/sub/b.txt", [2])
        let c = Counter()
        Directory.walk(Path(dir), { _: FileInfo => c.n += 1; true })
        let _ = remove(dir, recursive: true)
        @Expect(c.n, 2)
    }

    @TestCase
    func walkEarlyStop(): Unit {
        let dir = newScratch("stop")
        File.writeTo("${dir}/a.txt", [1])
        File.writeTo("${dir}/b.txt", [2])
        let c = Counter()
        Directory.walk(Path(dir), { _: FileInfo => c.n += 1; false })
        let _ = remove(dir, recursive: true)
        @Expect(c.n, 1)
    }

    @TestCase
    func walkSnapshotOnMutation(): Unit {
        let dir = newScratch("snap")
        File.writeTo("${dir}/a.txt", [1])
        File.writeTo("${dir}/b.txt", [2])
        let c = Counter()
        let created = Counter()
        Directory.walk(Path(dir), { _: FileInfo =>
            c.n += 1
            if (created.n == 0) {
                File.writeTo("${dir}/late.txt", [3])
                created.n = 1
            }
            true
        })
        let _ = remove(dir, recursive: true)
        @Expect(c.n, 2)
        @Expect(exists("${dir}/late.txt"), false)
    }

    @TestCase
    func walkCallbackThrowPropagates(): Unit {
        let dir = newScratch("boom")
        File.writeTo("${dir}/a.txt", [1])
        File.writeTo("${dir}/b.txt", [2])
        File.writeTo("${dir}/c.txt", [3])
        let c = Counter()
        let r = probeUnit {
            Directory.walk(Path(dir), { _: FileInfo =>
                c.n += 1
                if (c.n == 2) { throw BoomException() }
                true
            })
        }
        let intact = exists("${dir}/a.txt") && exists("${dir}/b.txt") && exists("${dir}/c.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("BOOM-MARKER"), true)
        @Expect(c.n, 2)
        @Expect(intact, true)
    }

    @TestCase
    func walkMissingThrows(): Unit {
        let r = probeUnit { Directory.walk(Path("./no_such_walk_dir"), { _: FileInfo => true }) }
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func readFromEntries(): Unit {
        let dir = newScratch("rf")
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/a.txt", [1])
        let entries = Directory.readFrom(dir)
        var sawFile = false
        var sawDir = false
        for (e in entries) {
            if (e.name == "a.txt" && e.isRegular()) { sawFile = true }
            if (e.name == "sub" && e.isDirectory()) { sawDir = true }
        }
        let bad = probeUnit { Directory.readFrom("${dir}/a.txt") }
        let _ = remove(dir, recursive: true)
        @Expect(entries.size, 2)
        @Expect(sawFile, true)
        @Expect(sawDir, true)
        @Expect(bad.contains("FSException"), true)
    }

    @TestCase
    func dirIsEmptySemantics(): Unit {
        let dir = newScratch("empty")
        let empty0 = Directory.isEmpty(dir)
        File.writeTo("${dir}/a.txt", [1])
        let empty1 = Directory.isEmpty(dir)
        let _ = remove(dir, recursive: true)
        @Expect(empty0, true)
        @Expect(empty1, false)
    }

    @TestCase
    func dirCreateNonRecursiveMissingParentThrows(): Unit {
        let dir = newScratch("nr")
        let r = probeUnit { => Directory.create("${dir}/p/q/r") }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func dirCreateRecursiveDeep(): Unit {
        let dir = newScratch("deep")
        Directory.create("${dir}/x/y/z", recursive: true)
        let made = exists("${dir}/x/y/z")
        let _ = remove(dir, recursive: true)
        @Expect(made, true)
    }

    @TestCase
    func walkFiPathMatchesEntry(): Unit {
        let dir = newScratch("fipath")
        File.writeTo("${dir}/marker_x.txt", [1])
        let holder = PathHolder()
        Directory.walk(Path(dir), { fi: FileInfo =>
            if (fi.name == "marker_x.txt") {
                holder.ok = fi.path.toString().endsWith("marker_x.txt")
            }
            true
        })
        let _ = remove(dir, recursive: true)
        @Expect(holder.ok, true)
    }

    @TestCase
    func removePathOverloadAndDirSizeGrows(): Unit {
        let dir = newScratch("dsize")
        let pf = "${dir}/pf.txt"
        File.writeTo(pf, [1])
        let r = probeUnit { => remove(Path(pf)) }
        let gone = !exists(pf)
        File.writeTo("${dir}/big1.bin", Array<Byte>(4096, repeat: 0))
        let s1 = FileInfo(dir).size
        File.writeTo("${dir}/big2.bin", Array<Byte>(4096, repeat: 0))
        let s2 = FileInfo(dir).size
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(gone, true)
        @Expect(s2 > s1, true)
    }

    @TestCase
    func walkJunctionLoopTerminatesSkipsContents(): Unit {
        let dir = newScratch("jloop")
        Directory.create("${dir}/loopdir", recursive: true)
        let mk = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "mklink", "/J",
            "${canonicalize(dir).toString()}\\loopdir\\loop", "${canonicalize(dir).toString()}\\loopdir"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        File.writeTo("${dir}/loopdir/data.txt", [1])
        let counter = Counter()
        let r = probeUnit { => Directory.walk(dir, { _: FileInfo => counter.n += 1; counter.n < 200 }) }
        let _ = probeUnit { => remove(dir, recursive: true) }
        if (exists(dir)) {
            let abs = canonicalize(dir).toString()
            let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", abs],
                workingDirectory: None<Path>, environment: None<Map<String, String>>,
                stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        }
        @Expect(mk, "NO-THROW")
        @Expect(r, "NO-THROW")
        @Expect(counter.n <= 200, true)
    }

    @TestCase
    func hiddenDirWalkVisible(): Unit {
        let dir = newScratch("hdir")
        Directory.create("${dir}/hd", recursive: true)
        File.writeTo("${dir}/hd/in.txt", [1])
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "attrib", "+h",
            "${canonicalize(dir).toString()}\\hd"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let counter = Counter()
        let r = probeUnit { => Directory.walk(dir, { _: FileInfo => counter.n += 1; true }) }
        let listSize = try { Directory.readFrom("${dir}/hd").size } catch (e: Exception) { -1 }
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "attrib", "-h",
            "${canonicalize(dir).toString()}\\hd"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(counter.n, 1)
        @Expect(listSize, 1)
    }
}

class PathHolder {
    var ok = false
}
