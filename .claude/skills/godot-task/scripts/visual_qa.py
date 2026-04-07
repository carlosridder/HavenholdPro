#!/usr/bin/env python3
"""Visual QA — analyze game screenshots against reference via Kimi (Moonshot).

Two modes:
  Static:  visual_qa.py [--context "..."] reference.png screenshot.png
  Dynamic: visual_qa.py [--context "..."] reference.png frame1.png frame2.png ...

Static mode (2 images): reference + single game screenshot. For static scenes.
Dynamic mode (3+ images): reference + frame sequence at 1 FPS cadence. For motion.

--context: Task context (Goal, Requirements, Verify) for goal verification.
Requires: KIMI_API_KEY in environment. Optional: KIMI_MODEL (defaults to moonshot-v1-8k-vision-preview).

Pure standard library — no external dependencies.
"""

import base64
import json
import os
import ssl
import sys
import urllib.request
from pathlib import Path

STATIC_PROMPT = Path(__file__).parent / "static_prompt.md"
DYNAMIC_PROMPT = Path(__file__).parent / "dynamic_prompt.md"


def _image_to_data_url(path: Path) -> str:
    ext = path.suffix.lower()
    if ext in (".jpg", ".jpeg"):
        mime = "image/jpeg"
    elif ext == ".gif":
        mime = "image/gif"
    elif ext == ".webp":
        mime = "image/webp"
    else:
        mime = "image/png"
    encoded = base64.b64encode(path.read_bytes()).decode("utf-8")
    return f"data:{mime};base64,{encoded}"


def _call_kimi(api_key: str, model: str, messages: list) -> str:
    payload = {
        "model": model,
        "messages": messages,
        "temperature": 0.3,
    }
    data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(
        "https://api.moonshot.cn/v1/chat/completions",
        data=data,
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {api_key}",
        },
        method="POST",
    )
    ctx = ssl.create_default_context()
    try:
        with urllib.request.urlopen(req, timeout=120, context=ctx) as resp:
            result = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="ignore")
        raise RuntimeError(f"Kimi API HTTP {e.code}: {body}") from e

    if not result.get("choices") or not result["choices"][0].get("message", {}).get("content"):
        raise RuntimeError("Kimi returned empty response")

    return result["choices"][0]["message"]["content"]


def main():
    args = sys.argv[1:]
    context = None
    if len(args) >= 2 and args[0] == "--context":
        context = args[1]
        args = args[2:]

    if len(args) < 2:
        print(
            f"Usage: {sys.argv[0]} [--context \"task context\"] <reference.png> <screenshot.png> [frame2.png ...]",
            file=sys.stderr,
        )
        sys.exit(1)

    paths = [Path(p) for p in args]
    for p in paths:
        if not p.exists():
            print(f"Error: {p} not found", file=sys.stderr)
            sys.exit(1)

    api_key = os.environ.get("KIMI_API_KEY")
    if not api_key:
        print("Error: KIMI_API_KEY not set in environment", file=sys.stderr)
        sys.exit(1)

    model = os.environ.get("KIMI_MODEL", "moonshot-v1-8k-vision-preview")

    static = len(paths) == 2
    prompt = (STATIC_PROMPT if static else DYNAMIC_PROMPT).read_text(encoding="utf-8")
    if context:
        prompt += f"\n\n## Task Context\n\n{context}\n"

    content: list[dict] = [{"type": "text", "text": prompt}]
    content.append({"type": "text", "text": "Reference (visual target):"})
    content.append({"type": "image_url", "image_url": {"url": _image_to_data_url(paths[0])}})

    if static:
        content.append({"type": "text", "text": "Game screenshot:"})
        content.append({"type": "image_url", "image_url": {"url": _image_to_data_url(paths[1])}})
        desc = "static (reference + screenshot)"
    else:
        for i, p in enumerate(paths[1:], 1):
            content.append({"type": "text", "text": f"Frame {i}:"})
            content.append({"type": "image_url", "image_url": {"url": _image_to_data_url(p)}})
        desc = f"dynamic (reference + {len(paths) - 1} frames)"

    print(f"Analyzing {desc} with {model}...", file=sys.stderr)
    try:
        text = _call_kimi(api_key, model, [{"role": "user", "content": content}])
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)

    print(text)


if __name__ == "__main__":
    main()
