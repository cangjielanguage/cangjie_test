/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC:  %compiler %cmp_opt %f -o %output --test
// EXEC: %run %run_opt %output %run_args

@C
struct EmptyCType {}

@Test
public class TestMalloc {
    @TestCase
    func test_overflow() {
        var overflow = false
        try {
            let c = LibC.malloc<Int64>(count: Int64.Max)
            @Assert(c.isNull())
        } catch (_: OverflowException) {
            overflow = true
        }

        @Assert(!overflow)
    }

    @TestCase
    func test_zero_size() {
        // An empty @C struct has sizeOf == 0, so computing the allocation length divides by zero.
        @Assert(sizeOf<EmptyCType>() == 0)
        var emptyThrew = false
        try {
            let _ = LibC.malloc<EmptyCType>(count: 1)
        } catch (_: ArithmeticException) {
            emptyThrew = true
        }
        @Assert(emptyThrew)

        // VArray of length zero also has sizeOf == 0 and throws the same exception.
        @Assert(sizeOf<VArray<Int64, $0>>() == 0)
        var zeroArrayThrew = false
        try {
            let _ = LibC.malloc<VArray<Int64, $0>>(count: 10)
        } catch (_: ArithmeticException) {
            zeroArrayThrew = true
        }
        @Assert(zeroArrayThrew)

        // A zero count with a non-zero-sized type stays legal and keeps C malloc(0) semantics.
        let zeroCount = LibC.malloc<Int64>(count: 0)
        if (!zeroCount.isNull()) {
            unsafe { LibC.free(zeroCount) }
        }
    }
}
