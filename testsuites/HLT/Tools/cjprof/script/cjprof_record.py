# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# 
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import sys
import time
import signal
import subprocess
from subprocess import check_output
from optparse import OptionParser
import shlex

RECORD_TIMEOUT = 180
RECORD_GRACE = 30
RUN_BUDGET = 540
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
    else:
        print("\n -------- WARNING: record-data {0} is missing or empty -------- \n".format(outputfile))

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
    p = subprocess.Popen(
        cmd_list,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        start_new_session=True)

    out = None
    forced_stop = False
    try:
        out, _ = p.communicate(timeout=RUN_BUDGET)
    except subprocess.TimeoutExpired:
        forced_stop = True
        print("\n -------- WARNING: cjprof record did not finish in {0}s, stop it -------- \n".format(
            RUN_BUDGET))
    finally:
        # clean subprocess
        p.kill()
        clean_subprocess(p)
    if out is None:
        try:
            out, _ = p.communicate(timeout=KILL_GRACE)
        except subprocess.TimeoutExpired:
            out = None
    print_output(out)
    check_invalid_freq(samplingfreq, out)
    if forced_stop:
        print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
        sys.exit(1)
    check_record_data(outputfile)

def recording_attach(samplingfreq, inputfile, outputfile, run_env):
    """
    recording_attach: attach-mode to record report
    """
    if "cjnative" not in run_env:
        print("ERROR: run_env '{0}' does not support cjnative".format(run_env))
        sys.exit(1)
    print("\n -------- Run {} -------- \n".format(inputfile))
    cmd = "./{}".format(inputfile)
    cmd_list = shlex.split(cmd)
    p = subprocess.Popen(cmd_list, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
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
        sys.exit(1)

    print("\n -------- cjprof {0} real_pid: {1} -------- \n".format(inputfile, real_pid))
    print("\n -------- cjprof record {0} {1} {2}-------- \n".format('-f ' + str(samplingfreq), '-o ' + outputfile,
                                                                    '-p ' + real_pid))
    pwd = os.environ.get('PASSWORD', '')
    cangjie_home = os.environ['CANGJIE_HOME']
    cmd = "cjprof record {0} {1} {2}".format('-f ' + str(samplingfreq), '-o ' + outputfile, '-p ' + real_pid)
    cmd = f'echo {pwd} | sudo -S bash -c "source {cangjie_home}/envsetup.sh ; {cmd}"'
    print(f'cmd = {cmd}')
    p_record = subprocess.Popen(
        cmd,
        shell=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        start_new_session=True)
    out = None
    forced_stop = False
    start = time.time()
    try:
        # wait for cjprof to actually attach to the target and start sampling
        time.sleep(5)
        # wait until target subprocess to finish its work
        p.communicate(timeout=RECORD_TIMEOUT)
        # give cjprof the remaining run budget to finish and write record-data
        grace = max(RECORD_GRACE, RUN_BUDGET - (time.time() - start))
        try:
            out, _ = p_record.communicate(timeout=grace)
        except subprocess.TimeoutExpired:
            forced_stop = True
            print("\n -------- WARNING: cjprof still sampling {0}s after target exit, stop it -------- \n".format(
                int(grace)))
    except subprocess.TimeoutExpired:
        forced_stop = True
        print("\n -------- WARNING: target did not finish in {0}s, stop recording -------- \n".format(
            RECORD_TIMEOUT))
    finally:
        # Kill subprocess
        p.kill()
        p_record.kill()
        # Check to kill subprocess
        clean_subprocess(p)
        clean_subprocess(p_record)
    if out is None:
        try:
            out, _ = p_record.communicate(timeout=KILL_GRACE)
        except subprocess.TimeoutExpired:
            out = None
    print_output(out)
    check_invalid_freq(samplingfreq, out)
    if forced_stop:
        print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
        sys.exit(1)
    check_record_data(outputfile)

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
