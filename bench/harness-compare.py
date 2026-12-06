#!/usr/bin/env python3
"""Same model, same task, four harnesses: pi, Claude Code, and each inside Emacs agent-shell.

  bench/harness-compare.py --model nemotron-3.5-lightning-64k --trials 3

Needs an ollama model, pi, claude, emacs and pi-acp. Every run gets a fresh temp dir
and is graded by executing the file it wrote. pi runs tools without asking.
The Claude arms use your own Claude Code permission settings, and nothing here approves
prompts, so they are off by default: they fail unless those settings allow the tools.
Arm order rotates per trial so no arm always runs first. Emacs startup is in
wall_s; agent_s starts at prompt submission. For the CLI arms the two are equal.
"""
import argparse, json, os, re, subprocess, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
TASK = ("Create fizzbuzz.py printing FizzBuzz for 1..15 (one item per line), "
        "then run it with python3 and report the output.")
WANT = "\n".join("FizzBuzz" if i % 15 == 0 else "Fizz" if i % 3 == 0 else
                 "Buzz" if i % 5 == 0 else str(i) for i in range(1, 16))

def claude_env(m):
    e = dict(os.environ, ANTHROPIC_BASE_URL="http://127.0.0.1:11434", ANTHROPIC_AUTH_TOKEN="ollama",
             ANTHROPIC_API_KEY="", CLAUDE_CODE_MAX_CONTEXT_TOKENS="65536",
             CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC="1")
    for k in ("MODEL", "DEFAULT_OPUS_MODEL", "DEFAULT_SONNET_MODEL", "DEFAULT_HAIKU_MODEL"):
        e["ANTHROPIC_" + k] = m
    return e

def command(arm, m, timeout):
    if arm == "pi":
        return ["pi", "-p", "--provider", "local-ollama", "--model", m, TASK], dict(os.environ)
    if arm == "claude":
        return ["claude", "-p", TASK, "--model", m], claude_env(m)
    return (["emacs", "-Q", "--batch", "-l", str(HERE / "emacs-arm.el")],
            dict(os.environ, ARM=arm.split("-")[1], MODEL=m, TASK=TASK, TIMEOUT=str(timeout)))

def grade(d):
    f = d / "fizzbuzz.py"
    if not f.exists():
        return False
    try:
        r = subprocess.run(["python3", str(f)], capture_output=True, text=True, timeout=60)
    except subprocess.TimeoutExpired:
        print(f"grader timed out on {f}", flush=True)
        return False
    return r.stdout.strip() == WANT

def run(arm, m, timeout):
    with tempfile.TemporaryDirectory(prefix=f"hc-{arm}-") as t:
        cmd, env = command(arm, m, timeout)
        s, timed_out, out = time.time(), False, ""
        try:
            r = subprocess.run(cmd, cwd=t, env=env, stdin=subprocess.DEVNULL,
                               capture_output=True, text=True, timeout=timeout + 30)
            out = r.stdout + r.stderr
        except subprocess.TimeoutExpired:
            timed_out = True
        wall = agent = time.time() - s
        a, b = re.search(r"BENCH_START ([\d.]+)", out), re.search(r"BENCH_END ([\d.]+) done=(\w+)", out)
        if a and b:
            agent = float(b[1]) - float(a[1])
            timed_out |= b[2] == "nil"
        return dict(arm=arm, model=m, passed=grade(Path(t)), timeout=timed_out,
                    wall_s=round(wall, 1), agent_s=round(agent, 1), tail=out[-600:])

p = argparse.ArgumentParser()
p.add_argument("--model", required=True)
p.add_argument("--trials", type=int, default=3)
p.add_argument("--timeout", type=int, default=900)
p.add_argument("--arms", default="pi,emacs-pi")
p.add_argument("--out", default="harness-compare.jsonl")
a = p.parse_args()
arms = a.arms.split(",")
subprocess.run(["ollama", "run", a.model, "hi"], stdin=subprocess.DEVNULL,
               capture_output=True, check=True, timeout=300)  # load the model first
with open(a.out, "a") as f:
    for n in range(a.trials):
        for arm in arms[n % len(arms):] + arms[:n % len(arms)]:
            r = run(arm, a.model, a.timeout)
            f.write(json.dumps(r) + "\n"); f.flush()
            print(f"{n+1} {arm:13} pass={r['passed']} agent={r['agent_s']}s wall={r['wall_s']}s timeout={r['timeout']}", flush=True)
