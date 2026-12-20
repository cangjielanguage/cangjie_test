/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Unix)EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
// (Unix)EXEC-PIPE: %run %run_opt %output %run_utest_opt %run_args 2>&1 | compare %f
// ASSERT:regex-begin .*PASSED.*: 1,.*SKIPPED.*: 0,.*ERROR.*: 0
// ASSERT:regex-next .*FAILED.*: 0

import std.unittest.*
import std.unittest.testmacro.*

/**
 * 测试头说明
 * line 1 EXEC: %compiler %cmp_opt %f %cmp_utest_opt -o %output
 * 编译指令，增加--test选项
 * line 2 EXEC-PIPE: %run %run_opt %output %run_utest_opt %run_args 2>&1 | compare %f
 * 执行测试用例并比较结果，test的返回值是 失败用例数量 + 错误用例数量
 * line 3-4 ASSERT:regex-begin
 * 对测试结果进行比较，通过个数，跳过，错误和失败
 *
 * 测试用例说明
 * 背景与目的（对应 issue：32 位 size_t 乘法溢出致堆溢出写）：
 * CJ_CORE_CountAndIndexOfByte / CJ_CORE_CountAndIndexString 为修复
 * 32 位目标（sizeof(size_t) == 4）下 sizeof(int64_t) * count 乘法回绕，
 * 在分配前增加溢出守卫（64 位目标上 SIZE_MAX / sizeof(int64_t) = 2^61，
 * 字符串长度上限远小于该值，守卫恒不触发），string.c 侧分配尺寸计算
 * 方式同步调整为先在 int64 域计算元素数再校验。
 * 32 位溢出路径需 sizeof(size_t) == 4 且约 512 MiB 以上字符串才能触达，
 * 64 位 LLT 环境无法直接覆盖，本用例在接近守卫门槛数量级的大字符串上
 * 看护分配尺寸计算重构与匹配扫描循环的正常功能回归（split 单字节/
 * 多字节分隔符、replace、lazySplit 均经由这两个 C 接口）。
 * 测试接口：
 * public func split(str: String): Array<String>
 * public func replace(old: String, new: String): String
 * public func lazySplit(str: String): Iterator<String>
 *
 * 功能分析：
 * 约 4.7 MiB 的大字符串上：split（单字节分隔符）分段数与内容正确，
 * replace 替换结果长度正确，不发生越界、崩溃或结果异常。
 */
@Test
public class Test_string_count_index_large {
    // 大字符串上 split/replace 经由 CountAndIndexOfByte/CountAndIndexString 的功能回归
    @TestCase
    func case_large_split_replace(): Unit {
        let chunk = "abcdefgh,"
        var sb = StringBuilder()
        for (_ in 0..524288) { // 约 4.7 MiB
            sb.append(chunk)
        }
        let big = sb.toString()
        @Expect(big.size, 4718592)
        let parts = big.split(",")
        @Expect(parts.size, 524289)
        @Expect(parts[0], "abcdefgh")
        @Expect(parts[524288], "")
        @Expect(big.replace(",", "|").size, big.size)
        @Expect(big.replace(",", "").size, big.size - 524288)
        var count = 0
        let it = big.lazySplit(",")
        while (it.next().isSome()) {
            count++
        }
        @Expect(count, 524289)
    }
}
