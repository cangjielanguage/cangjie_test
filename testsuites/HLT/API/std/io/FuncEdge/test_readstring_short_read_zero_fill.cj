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
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class CqSeekableZf16 <: InputStream & Seekable {
    let data: Array<Byte>
    var pos: Int64 = 0
    let injectAtPos: Int64
    var injected: Bool = false
    public var calls: Int64 = 0
    init(data: Array<Byte>, injectAtPos: Int64) {
        this.data = data
        this.injectAtPos = injectAtPos
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        if (pos >= data.size) {
            return 0
        }
        if (!injected && pos >= injectAtPos) {
            injected = true
            return 0
        }
        var take = data.size - pos
        if (take > 3) {
            take = 3
        }
        if (take > buffer.size) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        return take
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) =>
                pos = d
                d
            case Current(d) =>
                pos += d
                pos
            case End(d) =>
                pos = data.size + d
                pos
        }
    }
    public prop position: Int64 {
        get() { pos }
    }
    public prop remainLength: Int64 {
        get() {
            let r = data.size - pos
            if (r < 0) { 0 } else { r }
        }
    }
    public prop length: Int64 {
        get() { data.size }
    }
}

class RemainLiesSrc31 <: InputStream & Seekable {
    let data: Array<Byte>
    var pos: Int64 = 0
    init(data: Array<Byte>) {
        this.data = data
    }
    public func read(buffer: Array<Byte>): Int64 {
        var take = data.size - pos
        if (take > buffer.size) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        return take
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) =>
                pos = d
                d
            case Current(d) =>
                pos += d
                pos
            case End(d) =>
                pos = data.size + d
                pos
        }
    }
    public prop position: Int64 {
        get() { pos }
    }
    public prop remainLength: Int64 {
        get() { 0 }
    }
    public prop length: Int64 {
        get() { data.size }
    }
}

@Test
class TestReadStringShortReadZeroFill {
    @TestCase
    func redReadStringContentComplete(): Unit {
        let s = CqSeekableZf16("ABCDEFGH".toArray(), 9999)
        @Expect(readString(s), "ABCDEFGH")
    }

    @TestCase
    func redReadStringMakesMultipleReadCalls(): Unit {
        let s = CqSeekableZf16("ABCDEFGH".toArray(), 9999)
        let _ = readString(s)
        @Expect(s.calls >= 3, true)
    }

    @TestCase
    func redReadStringAtStartEofReturnsEmpty(): Unit {
        let s = CqSeekableZf16("ABCDEFGH".toArray(), 0)
        @Expect(readString(s), "")
    }

    @TestCase
    func redReadStringRemainLengthLiesReturnsEmpty(): Unit {
        let s = RemainLiesSrc31("0123456789".toArray())
        @Expect(readString(s), "0123456789")
    }

    @TestCase
    func greenReadStringByteBufferControl(): Unit {
        @Expect(readString(ByteBuffer("ABCDEFGH".toArray())), "ABCDEFGH")
    }
}
