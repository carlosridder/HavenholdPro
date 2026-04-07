# Visual Quality Assurance

Analyze game screenshots against the visual reference. Two modes based on scene type.

Powered by **Kimi** (Moonshot) instead of Gemini. Set `KIMI_API_KEY` in environment. Optional: `KIMI_MODEL` (defaults to `moonshot-v1-8k-vision-preview`).

Because Kimi has tighter multi-image limits than Gemini, the dynamic mode uses a **lower frame cadence**.

## Static Mode

For scenes without meaningful motion (decoration, terrain, UI). Two images: reference + one game screenshot.

```bash
mkdir -p visual-qa
N=$(ls visual-qa/*.md 2>/dev/null | wc -l); N=$((N + 1))
python3 ${CLAUDE_SKILL_DIR}/scripts/visual_qa.py \
  --context "Goal: ...\nRequirements: ...\nVerify: ..." \
  reference.png screenshots/{task}/frame0003.png > visual-qa/${N}.md
```

Pick a representative frame (not the first — often has init artifacts).

## Dynamic Mode

For scenes with motion, animation, or physics. Reference + frames at **1 FPS cadence** — every Nth frame where N = capture_fps.

Kimi typically handles ~20–30 images comfortably. If you still hit limits, reduce further (e.g., `STEP=capture_fps*2` for 0.5 FPS) or fall back to static mode on a key frame.

```bash
# Example: captured at --fixed-fps 10 → step=10, select every 10th frame
# 10s at 10fps = 100 frames → 10 selected frames + 1 reference = 11 images
mkdir -p visual-qa
N=$(ls visual-qa/*.md 2>/dev/null | wc -l); N=$((N + 1))
STEP=10  # capture_fps (1 FPS cadence)
FRAMES=$(ls screenshots/{task}/frame*.png | awk "NR % $STEP == 0")
python3 ${CLAUDE_SKILL_DIR}/scripts/visual_qa.py \
  --context "Goal: ...\nRequirements: ...\nVerify: ..." \
  reference.png $FRAMES > visual-qa/${N}.md
```

## --context

Pass the task's **Goal**, **Requirements**, and **Verify** from PLAN.md. The QA has two objectives:
1. **Quality verification (primary):** visual defects, bugs, implementation shortcuts — problems regardless of what the task asked for.
2. **Goal verification (secondary):** does the output match what was requested?

## Common

- Output: markdown report with verdict (`pass`/`fail`/`warning`), reference match, goal assessment, per-issue details
- Severity: `major`/`minor` = must fix; `note` = cosmetic, can ship
- Caller saves stdout to `visual-qa/{N}.md` (sequential) — committed as test evidence
- Requires `KIMI_API_KEY` in environment
- Depends on `openai` Python package (Kimi uses OpenAI-compatible SDK)

## API Failure (Non-blocking)

If `visual_qa.py` exits with a non-zero code (e.g., HTTP 401/429/500 from Kimi), capture the error message, save it as `visual-qa/skipped_{N}.md` (or simply note it in the task report), and **treat automated VQA as skipped**. The task executor must still proceed with its own manual visual verification (step 10 of the workflow). Do not abort the task solely because the automated VQA API is unavailable.

## Handling Failures

When verdict is **fail**, treat the issues as user feedback — VQA is usually accurate. Read each issue and act:

- **Fixable** (placement, scale, materials, spatial bugs, clipping, z-fighting, animation logic) — fix it, re-capture, re-run VQA.
- **Unfixable from here** (wrong assets, wrong approach, architectural mismatch) — stop. Report failure to the orchestrator with the VQA issues so it can replan or change assets.

Max 3 fix-and-rerun cycles. If still failing after 3, the root cause is upstream — report all remaining issues to the orchestrator.
