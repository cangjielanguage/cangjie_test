# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# 
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import sys
import time
import signal
import tempfile
import subprocess

RECORD_TIMEOUT = 60
RECORD_ATTEMPTS = 5
TOTAL_BUDGET = 300
RETRY_DELAY = 1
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
        return True
    if os.path.isfile(outputfile) and os.path.getsize(outputfile) > 0:
        print("\n -------- record-data {0} generated, size {1} -------- \n".format(
            outputfile, os.path.getsize(outputfile)))
        return True
    print("\n -------- WARNING: record-data {0} is missing or empty -------- \n".format(outputfile))
    return False

def remove_output_file(outputfile):
    if outputfile is None or not os.path.isfile(outputfile):
        return
    try:
        os.remove(outputfile)
    except OSError:
        pass

def read_text(path):
    if not os.path.isfile(path):
        return ""
    try:
        with open(path, "rb") as f:
            return f.read().decode("utf-8", errors="replace")
    except OSError:
        return ""

def wait_for_exit(p, timeout):
    start = time.time()
    timed_out = False
    while True:
        if p.poll() is not None:
            break
        if time.time() - start > timeout:
            timed_out = True
            break
        time.sleep(0.2)
    return timed_out

def run_record_once(cmd, outputfile, timeout):
    fd, out_path = tempfile.mkstemp(prefix="cjprof_bounded_", suffix=".log")
    os.close(fd)
    try:
        with open(out_path, "wb") as out_file:
            p = subprocess.Popen(cmd, stdout=out_file, stderr=subprocess.STDOUT,
                                 start_new_session=True)
            timed_out = wait_for_exit(p, timeout)
        p.kill()
        clean_subprocess(p)
        out_text = read_text(out_path)
        if out_text:
            print("\n -------- cjprof output: -------- \n")
            print(out_text)
        data_ok = check_record_data(outputfile)
        ok = (not timed_out) and data_ok
        if ok and p.returncode != 0:
            print("\n -------- WARNING: cjprof exited with rc={0}, but record-data was generated -------- \n".format(
                p.returncode))
        return ok, p.returncode, timed_out
    finally:
        try:
            os.remove(out_path)
        except OSError:
            pass

def main():
    cjprof_args = sys.argv[1:]
    if not cjprof_args:
        print("ERROR: missing cjprof arguments, usage: cjprof_record_bounded.py <cjprof-args...>")
        sys.exit(1)
    cmd = ["cjprof"] + cjprof_args
    outputfile = find_output_file(cjprof_args)
    print("\n -------- cjprof {0} -------- \n".format(" ".join(cjprof_args)))
    deadline = time.time() + TOTAL_BUDGET
    last_returncode = None
    for attempt in range(1, RECORD_ATTEMPTS + 1):
        remaining = deadline - time.time()
        if remaining <= 1:
            break
        remove_output_file(outputfile)
        ok, last_returncode, timed_out = run_record_once(
            cmd, outputfile, min(RECORD_TIMEOUT, remaining))
        if ok:
            sys.exit(0)
        print("\n -------- WARNING: cjprof attempt {0}/{1} failed (rc={2}, timeout={3}) -------- \n".format(
            attempt, RECORD_ATTEMPTS, last_returncode, timed_out))
        if attempt < RECORD_ATTEMPTS and time.time() < deadline:
            time.sleep(RETRY_DELAY)
    print("\n -------- ERROR: cjprof failed after {0} attempts -------- \n".format(RECORD_ATTEMPTS))
    sys.exit(last_returncode if last_returncode is not None and last_returncode != 0 else 1)

if __name__ == "__main__":
    main()
