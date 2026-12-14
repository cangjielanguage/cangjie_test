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

func endianName(e: Endian): String {
    return match (e) { case Endian.Big => "Big" case Endian.Little => "Little" }
}

func annoName(k: AnnotationKind): String {
    return match (k) {
        case AnnotationKind.EnumConstructor => "EnumConstructor"
        case AnnotationKind.Extension => "Extension"
        case AnnotationKind.GlobalFunction => "GlobalFunction"
        case AnnotationKind.GlobalVariable => "GlobalVariable"
        case AnnotationKind.Init => "Init"
        case AnnotationKind.MemberFunction => "MemberFunction"
        case AnnotationKind.MemberProperty => "MemberProperty"
        case AnnotationKind.MemberVariable => "MemberVariable"
        case AnnotationKind.Parameter => "Parameter"
        case AnnotationKind.Type => "Type"
        case _ => "?"
    }
}

func tsName(t: ThreadState): String {
    return match (t) { case ThreadState.Running => "Running" case ThreadState.Pending => "Pending" case ThreadState.Terminated => "Terminated" case ThreadState.Ready => "Ready" case _ => "?" }
}

enum Color { Red | Green | Blue }

func colorName(c: Color): String {
    return match (c) { case Color.Red => "Red" case Color.Green => "Green" case Color.Blue => "Blue" }
}

@Test
class TestEnumMatrix {
    @TestCase
    func endianPlatform(): Unit {
        @Expect(endianName(Endian.Platform), "Little")
        @Expect(endianName(Endian.Big), "Big")
        @Expect(endianName(Endian.Little), "Little")
    }

    @TestCase
    func annoTenMembers(): Unit {
        @Expect(annoName(AnnotationKind.EnumConstructor), "EnumConstructor")
        @Expect(annoName(AnnotationKind.Extension), "Extension")
        @Expect(annoName(AnnotationKind.GlobalFunction), "GlobalFunction")
        @Expect(annoName(AnnotationKind.GlobalVariable), "GlobalVariable")
        @Expect(annoName(AnnotationKind.Init), "Init")
        @Expect(annoName(AnnotationKind.MemberFunction), "MemberFunction")
        @Expect(annoName(AnnotationKind.MemberProperty), "MemberProperty")
        @Expect(annoName(AnnotationKind.MemberVariable), "MemberVariable")
        @Expect(annoName(AnnotationKind.Parameter), "Parameter")
        @Expect(annoName(AnnotationKind.Type), "Type")
    }

    @TestCase
    func threadStateMatch(): Unit {
        let ts = ThreadState.Running
        @Expect(tsName(ts), "Running")
        @Expect(tsName(ThreadState.Ready), "Ready")
        @Expect((match (ts) { case ThreadState.Running => "R" case ThreadState.Ready => "RDY" case _ => "T" }), "R")
    }

    @TestCase
    func customEnum(): Unit {
        @Expect(colorName(Color.Red), "Red")
        @Expect(colorName(Color.Blue), "Blue")
    }
}
