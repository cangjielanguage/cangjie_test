# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# 
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import sys
import signal
import subprocess

RECORD_TIMEOUT = 180
KILL_GRACE = 10

def stop_process_group(p, sig):
    if not hasattr(os, 'killpg'):
        return
    try:
        os.killpg(p.pid, sig)
    except (ProcessLookupError, PermissionError):
        pass

def clean_subprocess(p):
    """
    clean_subprocess: SIGTERM the whole process group, then SIGKILL survivors
    """
    stop_process_group(p, signal.SIGTERM)
    try:
        p.wait(timeout=KILL_GRACE)
        return
    except subprocess.TimeoutExpired:
        pass
    stop_process_group(p, signal.SIGKILL)
    p.kill()
    try:
        p.wait(timeout=KILL_GRACE)
    except subprocess.TimeoutExpired:
        print("ERROR: process {0} still alive after SIGKILL".format(p.pid))

def find_output_file(args):
    for i, arg in enumerate(args[:-1]):
        if arg in ("-o", "--output") and not args[i + 1].startswith("-"):
            return args[i + 1]
    return None

def check_record_data(outputfile):
    if outputfile is None:
        return
    if os.path.isfile(outputfile) and os.path.getsize(outputfile) > 0:
        print("\n -------- record-data {0} generated, size {1} -------- \n".format(
            outputfile, os.path.getsize(outputfile)))
    else:
        print("\n -------- WARNING: record-data {0} is missing or empty -------- \n".format(outputfile))

def main():
    cjprof_args = sys.argv[1:]
    if not cjprof_args:
        print("ERROR: missing cjprof arguments, usage: cjprof_record_bounded.py <cjprof-args...>")
        sys.exit(1)
    cmd = ["cjprof"] + cjprof_args
    print("\n -------- cjprof {0} -------- \n".format(" ".join(cjprof_args)))
    p = subprocess.Popen(cmd, start_new_session=True)
    timed_out = False
    try:
        p.communicate(timeout=RECORD_TIMEOUT)
    except subprocess.TimeoutExpired:
        timed_out = True
        print("\n -------- WARNING: cjprof did not finish in {0}s, stop it -------- \n".format(
            RECORD_TIMEOUT))
    finally:
        # clean subprocess
        p.kill()
        clean_subprocess(p)
    check_record_data(find_output_file(cjprof_args))
    if timed_out:
        sys.exit(1)
    sys.exit(p.returncode if p.returncode is not None else 1)

if __name__ == "__main__":
    main()
