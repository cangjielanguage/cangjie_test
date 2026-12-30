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
from subprocess import check_output
from optparse import OptionParser
import shlex

ATTEMPT_TIMEOUT = 180
TOTAL_BUDGET = 540
RECORD_ATTEMPTS = 5
RETRY_DELAY = 1
KILL_GRACE = 10

def sampling_exit(samplingfreq, subprocess):
    # Execute error-cases: with samplingfreq
    if int(samplingfreq) <= 0:
        sys.exit(1)

def stop_process_group(p, sig):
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

def check_record_data(outputfile):
    if os.path.isfile(outputfile) and os.path.getsize(outputfile) > 0:
        print("\n -------- record-data {0} generated, size {1} -------- \n".format(
            outputfile, os.path.getsize(outputfile)))
        return True
    print("\n -------- WARNING: record-data {0} is missing or empty -------- \n".format(outputfile))
    return False

def remove_output_file(outputfile):
    if not os.path.isfile(outputfile):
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

def recording_launch(samplingfreq, inputfile, outputfile, run_env):
    """
    recording_launch: launch-mode to record report
    """
    pwd = os.environ.get('PASSWORD', '')
    cangjie_home = os.environ['CANGJIE_HOME']
    if "cjnative" not in run_env:
        print("ERROR: run_env '{0}' does not support cjnative".format(run_env))
        sys.exit(1)
    cmd = "cjprof record {0} {1} {2}".format(inputfile, '-f ' + str(samplingfreq), '-o ' + outputfile)
    cmd = f'echo {pwd} | sudo -S bash -c "source {cangjie_home}/envsetup.sh ; {cmd}"'
    print(f'cmd = {cmd}')
    deadline = time.time() + TOTAL_BUDGET
    last_timed_out = False
    for attempt in range(1, RECORD_ATTEMPTS + 1):
        remaining = deadline - time.time()
        if remaining <= 1:
            break
        remove_output_file(outputfile)
        fd, out_path = tempfile.mkstemp(prefix="cjprof_launch_", suffix=".log")
        os.close(fd)
        timed_out = False
        try:
            with open(out_path, "wb") as out_file:
                p = subprocess.Popen(
                    cmd,
                    shell=True,
                    stdout=out_file,
                    stderr=subprocess.STDOUT,
                    start_new_session=True)
                try:
                    # Execute error-cases: with samplingfreq
                    if samplingfreq != "max": sampling_exit(samplingfreq, p)
                    timed_out = wait_for_exit(p, min(ATTEMPT_TIMEOUT, remaining))
                finally:
                    p.kill()
                    clean_subprocess(p)
            out_text = read_text(out_path)
            if out_text:
                print("\n -------- cjprof record output: -------- \n")
                print(out_text)
        finally:
            try:
                os.remove(out_path)
            except OSError:
                pass
        last_timed_out = timed_out
        if timed_out:
            print("\n -------- WARNING: cjprof record did not finish in {0}s, stop it -------- \n".format(
                min(ATTEMPT_TIMEOUT, remaining)))
            if attempt < RECORD_ATTEMPTS and time.time() < deadline:
                print("\n -------- WARNING: cjprof record attempt {0}/{1} timeout, retry -------- \n".format(
                    attempt, RECORD_ATTEMPTS))
                time.sleep(RETRY_DELAY)
                continue
            print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
            sys.exit(1)
        data_ok = check_record_data(outputfile)
        if data_ok:
            if p.returncode != 0:
                print("\n -------- WARNING: cjprof record exited with rc={0}, but record-data was generated -------- \n".format(
                    p.returncode))
            return
        if attempt < RECORD_ATTEMPTS and time.time() < deadline:
            print("\n -------- WARNING: cjprof record attempt {0}/{1} failed (rc={2}), retry -------- \n".format(
                attempt, RECORD_ATTEMPTS, p.returncode))
            time.sleep(RETRY_DELAY)
    if last_timed_out:
        print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
    else:
        print("\n -------- ERROR: cjprof record failed after {0} attempts -------- \n".format(RECORD_ATTEMPTS))
    sys.exit(1)

if __name__ == "__main__":
    parser = OptionParser()
    parser.add_option("-f", "--freq", action="store",
                      dest="samplingfreq",
                      default=1000,
                      help="cjprof-record sampling frequency")
    parser.add_option("-i", "--input", action="store",
                      dest="inputfile",
                      help="inputfile compile-result")
    parser.add_option("-o", "--output", action="store",
                      dest="outputfile",
                      default="cjprof.data",
                      help="outputfile record-result")
    parser.add_option("-p", "--pid", action="store",
                      dest="pid",
                      default=False,
                      help="pid you want to attach")
    (options, args) = parser.parse_args()
    run_env = sys.argv[5]
    recording_launch(options.samplingfreq, options.inputfile, options.outputfile, run_env)
