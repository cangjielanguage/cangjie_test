/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package array;

import org.openjdk.jmh.annotations.*;
import org.openjdk.jmh.infra.Blackhole;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;

import java.util.Arrays;
import java.util.concurrent.TimeUnit;

@BenchmarkMode(Mode.AverageTime)
@Warmup(iterations = 1, time = 1)
@OutputTimeUnit(TimeUnit.NANOSECONDS)
@Measurement(iterations = 1)
@Fork(1)
@State(Scope.Benchmark)
public class BenchmarkArrayBracketsGet {
    static long[] arr_D1_32 = new long[32];
    static long[] arr_D1_256 = new long[256];
    static long[] arr_D1_2048 = new long[2048];
    static long[] arr_D1_1048576 = new long[1048576];

    static long[][] arr_D2_32 = new long[32][32];
    static long[][] arr_D2_256 = new long[256][256];
    static long[][] arr_D2_2048 = new long[2048][2048];

    static long[][][] arr_D3_32 = new long[32][32][32];
    static long[][][] arr_D3_256 = new long[256][256][256];

    static int index32 = 32 / 2;
    static int index256 = 256 / 2;
    static int index2048 = 2048 / 2;
    static int index1048576 = 1048576 / 2;

    @Setup(Level.Trial)
    public void setup() {
        Arrays.fill(arr_D1_32, 0);
        Arrays.fill(arr_D1_256, 0);
        Arrays.fill(arr_D1_2048, 0);
        Arrays.fill(arr_D1_1048576, 0);
        for (long[] singleArray : arr_D2_32) {
            Arrays.fill(singleArray, 0);
        }
        for (long[] singleArray : arr_D2_256) {
            Arrays.fill(singleArray, 0);
        }
        for (long[] singleArray : arr_D2_2048) {
            Arrays.fill(singleArray, 0);
        }

        for (long[][] Array_D2 : arr_D3_32) {
            for (long[] Array_D3 : Array_D2) {
                Arrays.fill(Array_D3, 0);
            }
        }
        for (long[][] Array_D2 : arr_D3_256) {
            for (long[] Array_D3 : Array_D2) {
                Arrays.fill(Array_D3, 0);
            }
        }
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD1(Blackhole blackhole) {
        int index = 32 / 2;
        blackhole.consume(arr_D1_32[index]);
    }

    // Use non-final static indices rather than direct numbers
    // to avoid compile-time constant indices
    @Benchmark
    public void BenchmarkArrayBracketsGetD1_N32(Blackhole blackhole) {
        blackhole.consume(arr_D1_32[index32]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD1_N256(Blackhole blackhole) {
        blackhole.consume(arr_D1_256[index256]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD1_N2048(Blackhole blackhole) {
        blackhole.consume(arr_D1_2048[index2048]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD1_N1048576(Blackhole blackhole) {
        blackhole.consume(arr_D1_1048576[index1048576]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD2(Blackhole blackhole) {
        int index = 32 / 2;
        blackhole.consume(arr_D2_32[index][index]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD2_N32(Blackhole blackhole) {
        blackhole.consume(arr_D2_32[index32][index32]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD2_N256(Blackhole blackhole) {
        blackhole.consume(arr_D2_256[index256][index256]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD2_N2048(Blackhole blackhole) {
        blackhole.consume(arr_D2_2048[index2048][index2048]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD3(Blackhole blackhole) {
        int index = 32 / 2;
        blackhole.consume(arr_D3_32[index][index][index]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD3_N32(Blackhole blackhole) {
        blackhole.consume(arr_D3_32[index32][index32][index32]);
    }

    @Benchmark
    public void BenchmarkArrayBracketsGetD3_N256(Blackhole blackhole) {
        blackhole.consume(arr_D3_256[index256][index256][index256]);
    }

    public static void main(String[] args) throws RunnerException {
        Options opt = new OptionsBuilder()
                .include(array.BenchmarkArrayBracketsGet.class.getSimpleName())
                .forks(1)
                .build();
        new Runner(opt).run();
    }
}
