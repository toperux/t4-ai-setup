#!/usr/bin/env python3
"""Remind Copilot to refresh a graphify graph after source edits."""

import json
import os
import sys


def main():
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        print("{}")
        return

    cwd = payload.get("cwd") or os.getcwd()
    graph = os.path.join(cwd, "graphify-out", "graph.json")
    if os.path.isfile(graph):
        print(
            json.dumps(
                {
                    "additionalContext": (
                        "graphify: source changed. When the edits of this task are done, "
                        "run `graphify update .` in the repo root. Standing instruction: "
                        "do not ask first (AST-only, no API cost)."
                    )
                }
            )
        )
    else:
        print("{}")


if __name__ == "__main__":
    main()
