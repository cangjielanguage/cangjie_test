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

TARGET_TIMEOUT = 480
ATTEMPT_TIMEOUT = 180
RECORD_ATTEMPTS = 5
RETRY_DELAY = 1
TOTAL_BUDGET = 540
KILL_GRACE = 10
INVALID_FREQ_WARNING = "Invalid frequency value"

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

def print_output(out):
    if out:
        print("\n -------- cjprof record output: -------- \n")
        print(out.decode('utf-8', errors='replace'))

def check_invalid_freq(samplingfreq, output):
    # Execute error-cases: with samplingfreq
    if samplingfreq == "max" or int(samplingfreq) > 0:
        return
    text = output.decode('utf-8', errors='replace') if output else ""
    if INVALID_FREQ_WARNING.lower() in text.lower():
        print("\n -------- invalid frequency warning found in cjprof output, exit(1) -------- \n")
        sys.exit(1)
    print("\n -------- WARNING: invalid frequency warning not found in cjprof output, exit(0) -------- \n")
    sys.exit(0)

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

def read_bytes(path):
    if not os.path.isfile(path):
        return b""
    try:
        with open(path, "rb") as f:
            return f.read()
    except OSError:
        return b""

def is_retryable_freq(samplingfreq):
    return samplingfreq == "max" or int(samplingfreq) > 0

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
    print("\n -------- cjprof record {0} {1} {2} -------- \n".format(inputfile, '-f ' + str(samplingfreq),
                                                                     '-o ' + outputfile))
    cmd = "cjprof record {0} {1} {2}".format(inputfile, '-f ' + str(samplingfreq), '-o ' + outputfile)
    cmd_list = shlex.split(cmd)
    if "cjnative" not in run_env:
        print("ERROR: run_env '{0}' does not support cjnative".format(run_env))
        sys.exit(1)
    attempts = RECORD_ATTEMPTS if is_retryable_freq(samplingfreq) else 1
    deadline = time.time() + TOTAL_BUDGET
    last_timed_out = False
    for attempt in range(1, attempts + 1):
        remaining = deadline - time.time()
        if remaining <= 1:
            break
        remove_output_file(outputfile)
        fd, out_path = tempfile.mkstemp(prefix="cjprof_record_launch_", suffix=".log")
        os.close(fd)
        timed_out = False
        try:
            with open(out_path, "wb") as out_file:
                p = subprocess.Popen(
                    cmd_list,
                    stdout=out_file,
                    stderr=subprocess.STDOUT,
                    start_new_session=True)
                try:
                    timed_out = wait_for_exit(p, min(ATTEMPT_TIMEOUT, remaining))
                finally:
                    p.kill()
                    clean_subprocess(p)
            out = read_bytes(out_path)
        finally:
            try:
                os.remove(out_path)
            except OSError:
                pass
        last_timed_out = timed_out
        print_output(out)
        check_invalid_freq(samplingfreq, out)
        if timed_out:
            print("\n -------- WARNING: cjprof record did not finish in {0}s, stop it -------- \n".format(
                min(ATTEMPT_TIMEOUT, remaining)))
            if attempt < attempts and time.time() < deadline:
                print("\n -------- WARNING: cjprof record attempt {0}/{1} timeout, retry -------- \n".format(
                    attempt, attempts))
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
        if attempt < attempts and time.time() < deadline:
            print("\n -------- WARNING: cjprof record attempt {0}/{1} failed (rc={2}), retry -------- \n".format(
                attempt, attempts, p.returncode))
            time.sleep(RETRY_DELAY)
    if last_timed_out:
        print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
    else:
        print("\n -------- ERROR: cjprof record failed after {0} attempts -------- \n".format(attempts))
    sys.exit(1)

def run_attach_once(samplingfreq, inputfile, outputfile, deadline):
    print("\n -------- Run {} -------- \n".format(inputfile))
    cmd = "./{}".format(inputfile)
    cmd_list = shlex.split(cmd)
    p = subprocess.Popen(
        cmd_list,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.STDOUT,
        start_new_session=True)
    real_pid = None
    for _ in range(10):
        try:
            real_pid = subprocess.check_output(["pidof", inputfile]).split()[0].decode('utf-8')
            break
        except subprocess.CalledProcessError:
            time.sleep(0.5)
    if not real_pid:
        print("ERROR: failed to get pid of {}".format(inputfile))
        p.kill()
        clean_subprocess(p)
        return False, False, False, None, 1

    print("\n -------- cjprof {0} real_pid: {1} -------- \n".format(inputfile, real_pid))
    print("\n -------- cjprof record {0} {1} {2}-------- \n".format('-f ' + str(samplingfreq), '-o ' + outputfile,
                                                                    '-p ' + real_pid))
    pwd = os.environ.get('PASSWORD', '')
    cangjie_home = os.environ['CANGJIE_HOME']
    cmd = "cjprof record {0} {1} {2}".format('-f ' + str(samplingfreq), '-o ' + outputfile, '-p ' + real_pid)
    cmd = f'echo {pwd} | sudo -S bash -c "source {cangjie_home}/envsetup.sh ; {cmd}"'
    print(f'cmd = {cmd}')
    fd, out_path = tempfile.mkstemp(prefix="cjprof_attach_", suffix=".log")
    os.close(fd)
    timed_out = False
    target_timeout = False
    try:
        with open(out_path, "wb") as out_file:
            p_record = subprocess.Popen(
                cmd,
                shell=True,
                stdout=out_file,
                stderr=subprocess.STDOUT,
                start_new_session=True)
            start = time.time()
            target_deadline = min(start + TARGET_TIMEOUT, deadline)
            try:
                # wait for cjprof to actually attach to the target and start sampling
                time.sleep(5)
                while True:
                    target_done = p.poll() is not None
                    record_done = p_record.poll() is not None
                    if record_done:
                        break
                    now = time.time()
                    if now >= deadline:
                        timed_out = True
                        print("\n -------- WARNING: cjprof still sampling until {0}s budget, stop it -------- \n".format(
                            TOTAL_BUDGET))
                        break
                    if (not target_done) and now >= target_deadline:
                        timed_out = True
                        target_timeout = True
                        print("\n -------- WARNING: target did not finish in {0}s, stop recording -------- \n".format(
                            TARGET_TIMEOUT))
                        break
                    time.sleep(0.2)
            finally:
                # Kill subprocess
                p.kill()
                p_record.kill()
                # Check to kill subprocess
                clean_subprocess(p)
                clean_subprocess(p_record)
        out = read_bytes(out_path)
    finally:
        try:
            os.remove(out_path)
        except OSError:
            pass
    ok = not timed_out
    return ok, timed_out, target_timeout, out, p_record.returncode

def recording_attach(samplingfreq, inputfile, outputfile, run_env):
    """
    recording_attach: attach-mode to record report
    """
    if "cjnative" not in run_env:
        print("ERROR: run_env '{0}' does not support cjnative".format(run_env))
        sys.exit(1)
    attempts = RECORD_ATTEMPTS if is_retryable_freq(samplingfreq) else 1
    deadline = time.time() + TOTAL_BUDGET
    last_timed_out = False
    for attempt in range(1, attempts + 1):
        if deadline - time.time() <= 10:
            break
        remove_output_file(outputfile)
        ok, timed_out, target_timeout, out, returncode = run_attach_once(
            samplingfreq, inputfile, outputfile, deadline)
        last_timed_out = timed_out
        print_output(out)
        check_invalid_freq(samplingfreq, out)
        if timed_out:
            print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
            sys.exit(1)
        data_ok = check_record_data(outputfile)
        if ok and data_ok:
            if returncode != 0:
                print("\n -------- WARNING: cjprof record exited with rc={0}, but record-data was generated -------- \n".format(
                    returncode))
            return
        if attempt < attempts and time.time() < deadline:
            print("\n -------- WARNING: cjprof attach attempt {0}/{1} failed (rc={2}), retry -------- \n".format(
                attempt, attempts, returncode))
            time.sleep(RETRY_DELAY)
    if last_timed_out:
        print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
    else:
        print("\n -------- ERROR: cjprof attach failed after {0} attempts -------- \n".format(attempts))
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
    run_env = sys.argv[7]
    if not options.pid:
        recording_launch(options.samplingfreq, options.inputfile, options.outputfile, run_env)
    else:
        recording_attach(options.samplingfreq, options.inputfile, options.outputfile, run_env)
