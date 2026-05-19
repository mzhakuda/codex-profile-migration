---
name: reviewpractice
description: Very simple reviewer for Go practice tasks in the interview-prep vault. Use when Codex is asked to reviewpractice, check, review, or discuss a task under `2-practice/live-coding/Algorithms/problems/<id>` or `2-practice/live-coding/Concurrency/problems/<id>`.
---

# Review Practice

## Workflow

1. Find the task folder.
2. Read `README.md`.
3. Read `main.go`.
4. Compare the code to the README.
5. Say only what is wrong or that it is correct.

## Rules

- Do not run `go test`.
- Do not run `gofmt`.
- Do not auto-format.
- Do not write "residual risks".
- Do not mention missing tests unless the user asks.
- Do not run commands for Algorithms tasks unless the user explicitly asks.
- For Concurrency tasks, `go run -race .` is allowed if the program should terminate.

## Response Style

Keep it short.

Use this shape:

```text
Вердикт: корректно / есть проблема / ещё starter

<1-5 concrete points max>
```

Use file line links only for real issues. Do not add generic review boilerplate.
