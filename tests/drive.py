#!/usr/bin/env python3
"""Runs the installer in a terminal of its own and answers its questions.

drive.py <keys for the checklist> <command>...
The keys are typed into the extras checklist (for example "a" ticks all), then
Enter accepts it and Enter again answers "Proceed?".
"""
import os, pty, select, sys, time

keys, command = sys.argv[1], sys.argv[2:]
pid, fd = pty.fork()
if pid == 0:
    os.execvp(command[0], command)
seen, sent = b"", 0
steps = [(b"Enter accepts", keys.encode() + b"\r"), (b"Proceed?", b"\r")]
while True:
    try:
        ready, _, _ = select.select([fd], [], [], 600)
        chunk = os.read(fd, 65536) if ready else b""
    except OSError:
        break
    if not chunk:
        break
    sys.stdout.buffer.write(chunk); sys.stdout.buffer.flush()
    seen += chunk
    if sent < len(steps) and steps[sent][0] in seen:
        time.sleep(0.3)
        os.write(fd, steps[sent][1])
        seen, sent = b"", sent + 1
sys.exit(os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1]))
