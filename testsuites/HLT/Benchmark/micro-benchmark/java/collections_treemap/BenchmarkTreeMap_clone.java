/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package collections_treemap;

import org.openjdk.jmh.annotations.*;
import org.openjdk.jmh.infra.Blackhole;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;

import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.TimeUnit;

@BenchmarkMode(Mode.AverageTime)
@Warmup(iterations = 1, time = 1)
@OutputTimeUnit(TimeUnit.NANOSECONDS)
@Measurement(iterations = 1)
@State(Scope.Benchmark)
@Fork(1)
public class BenchmarkTreeMap_clone {
    // Match Cangjie TreeMap.clone(), which reinserts entries instead of Java's linear clone().
    private static <K, V> TreeMap<K, V> cloneByInsertion(TreeMap<K, V> source) {
        TreeMap<K, V> copy = new TreeMap<K, V>();
        for (Map.Entry<K, V> entry : source.entrySet()) {
            copy.put(entry.getKey(), entry.getValue());
        }
        return copy;
    }

    private TreeMap<Long, Long> mapInt64_16;
    private TreeMap<Long, Long> mapInt64_256;
    private TreeMap<Long, Long> mapInt64_2048;
    private TreeMap<Long, Long> mapInt64_16384;

    @Setup(Level.Trial)
    public void setup() {
        mapInt64_16 = new TreeMap<Long, Long>();
        for (long i = 0; i < 16; i++) {
            mapInt64_16.put(i, i);
        }

        mapInt64_256 = new TreeMap<Long, Long>();
        for (long i = 0; i < 256; i++) {
            mapInt64_256.put(i, i);
        }

        mapInt64_2048 = new TreeMap<Long, Long>();
        for (long i = 0; i < 2048; i++) {
            mapInt64_2048.put(i, i);
        }

        mapInt64_16384 = new TreeMap<Long, Long>();
        for (long i = 0; i < 16384; i++) {
            mapInt64_16384.put(i, i);
        }
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_Int64_N16(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapInt64_16));
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_Int64_N256(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapInt64_256));
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_Int64_N2048(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapInt64_2048));
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_Int64_N16384(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapInt64_16384));
    }

    private TreeMap<String, Long> mapString_16;
    private TreeMap<String, Long> mapString_256;
    private TreeMap<String, Long> mapString_2048;
    private TreeMap<String, Long> mapString_16384;

    @Setup(Level.Trial)
    public void setupStrings() {
        mapString_16 = new TreeMap<String, Long>();
        for (long i = 0; i < 16; i++) {
            mapString_16.put(String.valueOf(i), i);
        }

        mapString_256 = new TreeMap<String, Long>();
        for (long i = 0; i < 256; i++) {
            mapString_256.put(String.valueOf(i), i);
        }

        mapString_2048 = new TreeMap<String, Long>();
        for (long i = 0; i < 2048; i++) {
            mapString_2048.put(String.valueOf(i), i);
        }

        mapString_16384 = new TreeMap<String, Long>();
        for (long i = 0; i < 16384; i++) {
            mapString_16384.put(String.valueOf(i), i);
        }
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_String_N16(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapString_16));
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_String_N256(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapString_256));
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_String_N2048(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapString_2048));
    }

    @Benchmark
    public void BenchmarkTreeMap_clone_String_N16384(Blackhole blackhole) {
        blackhole.consume(cloneByInsertion(mapString_16384));
    }
    
    public static void main(String[] args) throws RunnerException {
        Options opt = new OptionsBuilder()
                .include(BenchmarkTreeMap_clone.class.getSimpleName())
                .forks(1)
                .build();
        new Runner(opt).run();
    }
}
