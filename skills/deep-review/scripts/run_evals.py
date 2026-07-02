#!/usr/bin/env python3
"""
run_evals.py — dependency-light binary eval harness for the deep-review skill.

Reads an eval.json, feeds each case's `input` to a target command on stdin, parses
one JSON object from the target's stdout, and checks deterministic assertions.
No second model is involved — every assertion is a hard pass/fail. Exit code is
non-zero if any case fails, so this drops straight into a Stop-hook gate.

Usage:
    python run_evals.py eval.json          # human-readable
    python run_evals.py eval.json --json   # machine-readable summary on stdout

eval.json schema: see references/tests-and-evals.md
Stdlib only — runs anywhere Python 3.8+ does.
"""
import json
import re
import subprocess
import sys

ASSERTS = {
    "equals":       lambda a, v: a == v,
    "not_equals":   lambda a, v: a != v,
    "contains":     lambda a, v: v in a if a is not None else False,
    "not_contains": lambda a, v: v not in a if a is not None else True,
    "gte":          lambda a, v: a is not None and a >= v,
    "lte":          lambda a, v: a is not None and a <= v,
    "regex":        lambda a, v: a is not None and re.search(v, str(a)) is not None,
    "is_true":      lambda a, v: a is True,
    "is_false":     lambda a, v: a is False,
}

_MISSING = object()


def dig(obj, path):
    """Dotted path into nested dict/list. 'a.b.0.c' -> obj['a']['b'][0]['c']."""
    if not path:
        return obj
    cur = obj
    for part in path.split("."):
        if isinstance(cur, list):
            try:
                cur = cur[int(part)]
            except (ValueError, IndexError):
                return _MISSING
        elif isinstance(cur, dict):
            if part not in cur:
                return _MISSING
            cur = cur[part]
        else:
            return _MISSING
    return cur


def run_target(target, case_input, timeout):
    """Run the target command, feed input on stdin, parse one JSON object from stdout."""
    try:
        proc = subprocess.run(
            target, shell=True, input=case_input,
            capture_output=True, text=True, timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        return None, f"timeout after {timeout}s"
    if proc.returncode != 0:
        return None, f"target exited {proc.returncode}: {proc.stderr.strip()[:200]}"
    out = proc.stdout.strip()
    try:
        return json.loads(out), None
    except json.JSONDecodeError as e:
        return None, f"target did not emit valid JSON ({e}): {out[:200]}"


def check_case(case, target, timeout):
    """Return (passed: bool, detail_lines: list[str])."""
    out, err = run_target(target, case.get("input", ""), timeout)
    if err:
        return False, [f"  ! {err}"]
    fails = []
    for a in case.get("assert", []):
        kind, path, want = a.get("type"), a.get("path", ""), a.get("value")
        fn = ASSERTS.get(kind)
        if fn is None:
            fails.append(f"  ! unknown assert type: {kind}")
            continue
        actual = dig(out, path)
        actual = None if actual is _MISSING else actual
        try:
            ok = fn(actual, want)
        except TypeError as e:
            ok = False
            actual = f"<type error: {e}>"
        if not ok:
            fails.append(f"  ✗ {kind}({path or '<root>'}) want={want!r} got={actual!r}")
    return (len(fails) == 0), fails


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    as_json = "--json" in sys.argv[1:]
    if not args:
        print("usage: run_evals.py eval.json [--json]", file=sys.stderr)
        return 2

    with open(args[0]) as f:
        spec = json.load(f)
    target = spec["target"]
    timeout = spec.get("timeout", 30)
    cases = spec.get("cases", [])

    results, passed = [], 0
    for case in cases:
        ok, detail = check_case(case, target, timeout)
        passed += ok
        results.append({"id": case.get("id", "?"), "passed": ok, "detail": detail})
        if not as_json:
            mark = "✓" if ok else "✗"
            print(f"[{mark}] {case.get('id', '?')}")
            for line in detail:
                print(line)

    total = len(cases)
    if as_json:
        print(json.dumps({
            "name": spec.get("name", args[0]),
            "passed": passed, "total": total,
            "results": results,
        }, indent=2))
    else:
        print(f"\n{passed}/{total} passed — {spec.get('name', args[0])}")

    return 0 if passed == total else 1


if __name__ == "__main__":
    sys.exit(main())
