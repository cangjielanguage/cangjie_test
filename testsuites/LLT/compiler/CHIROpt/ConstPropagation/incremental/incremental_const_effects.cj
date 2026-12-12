// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: static_value_initial.cj.in static_value_updated.cj.in
// EXEC: mkdir -p inc1 cache1
// EXEC: cp static_value_initial.cj.in inc1/a.cj
// EXEC: cp %f inc1/b.cj
// EXEC: %compiler -j 1 -O2 --experimental --incremental-compile --output-dir cache1 -p inc1 -o app_inc
// EXEC-PIPE: %run %run_opt cache1/app_inc %run_args | compare %f
/* SCAN
11
*/
// EXEC: cp static_value_updated.cj.in inc1/a.cj
// EXEC: %python -c "import os, time; t=time.time()+2; os.utime('inc1/a.cj', (t, t))"
// EXEC: %compiler -j 1 -O2 --experimental --incremental-compile --output-dir cache1 -p inc1 -o app_inc
// EXEC-PIPE: %run %run_opt cache1/app_inc %run_args | compare %f
/* SCAN
100
*/
// EXEC: mkdir -p inc4 cache4
// EXEC: cp static_value_initial.cj.in inc4/a.cj
// EXEC: cp %f inc4/b.cj
// EXEC: %compiler -j 4 -O2 --experimental --incremental-compile --output-dir cache4 -p inc4 -o app_inc
// EXEC-PIPE: %run %run_opt cache4/app_inc %run_args | compare %f
/* SCAN
11
*/
// EXEC: cp static_value_updated.cj.in inc4/a.cj
// EXEC: %python -c "import os, time; t=time.time()+2; os.utime('inc4/a.cj', (t, t))"
// EXEC: %compiler -j 4 -O2 --experimental --incremental-compile --output-dir cache4 -p inc4 -o app_inc
// EXEC-PIPE: %run %run_opt cache4/app_inc %run_args | compare %f
/* SCAN
100
*/
// EXEC: mkdir -p clean
// EXEC: cp static_value_updated.cj.in clean/a.cj
// EXEC: cp %f clean/b.cj
// EXEC: %compiler -O2 -p clean -o app_clean
// EXEC-PIPE: %run %run_opt ./app_clean %run_args | compare %f
/* SCAN
100
*/

package p
public func getV(): Int64 { S.V + 1 }
main() { println(getV()) }
