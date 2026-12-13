---
name: tmux-pane-safety
description: Safely inspect and message tmux panes (especially Claude Code and pi sessions). Trigger when the user asks to send instructions to a pane or window, delete/kill a pane, or talk to an orchestrator or workhorse session in tmux.
---

# tmux pane safety

## Before any action on a pane
1. List everything first: `tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index} win=#{window_name} pane=#{pane_id} cmd=#{pane_current_command} path=#{pane_current_path}'`.
2. Identify the target by the user's wording. Match the window name they gave (for example "Orchestrator"), then the pane whose `cmd` matches the session they named.
3. Check what the pane is before touching it: `tmux capture-pane -p -t <pane_id> -S -40 | tail -40`.
4. Ask the user to confirm if the pane is not clearly the one they named.

## Killing panes
- Never kill a pane without first confirming it is the one the user named. Note that a window can hold two panes: a Claude session and a `node` pi session. Read the window name and the pane's `cmd` and `path` before deciding which is which.
- A `node` pane may be the workhorse pi. Killing it cannot be undone. Only kill when the user names that exact pane.
- After killing, list the window again and report what remains.

## Messaging panes
- Use `pi-ask` only for sending to the pi in your own window. Do not use it for another window.
- To message a pane another session owns, use `tmux send-keys -t <pane_id> -l "<text>"` then `tmux send-keys -t <pane_id> Enter`. Use `-l` so the text is literal.
- Message the pane the user names. For an orchestrator that is its Claude session pane (`cmd` like `2.1.x`), not its `node` workhorse, unless the user says otherwise.
- Check the pane is idle first (no active spinner, no pending approval prompt). Do not send into a pane that is waiting on a permission prompt.
- Quote carefully. Long text with embedded quotes breaks in zsh. Write the text to a file and send it with `tmux load-buffer` + `tmux paste-buffer -t <pane_id>` when it's long or contains quotes.

## Background tasks
- Do not start a background command that sends to a pane. Verify the target before running it, and stop any queued job that may still send.

## Reporting
- Say which pane ID you acted on and why it was the right one.
- If you made a mistake, say so plainly and state what can and cannot be recovered.
