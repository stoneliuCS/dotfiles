---
name: task-log
description: Log to-dos as Google Tasks that Stone can check off. Trigger when the user says "add to my todos", "add a task", "log this task", "I need to do X", or asks to track something as a to-do rather than block time. Use calendar-reminder instead when the user wants time blocked on the calendar.
---

# Task log

To-dos go in Google Tasks so they can be checked off. Google Tasks shows items with a due date on the calendar as all-day entries, so a task is enough when no time block is needed. Use the `calendar-reminder` skill when the user wants a block of time.

## Steps

1. **Get the details.** Need a title and a due date. If the date is missing, ask one question. Add notes only if the user gave extra context.
2. **Load the tools.** Use ToolSearch with `select:mcp__vmcp-srv-google_workspace__manage_task,mcp__vmcp-srv-google_workspace__list_tasks`.
3. **Check for duplicates.** List the tasks in the "My Tasks" list (ID `MTY1MjYxNzQ1MTkxMjIzNjM2MjU6MDow`) and don't create a task that already exists.
4. **Create the task** with `manage_task`:
   - `action`: `create`
   - `task_list_id`: the My Tasks ID above
   - `title`: short, starts with a verb (e.g., "Submit Concur expenses")
   - `due`: RFC 3339 at midnight UTC, e.g. `2026-11-06T00:00:00Z`. Google Tasks keeps only the date.
   - `notes`: one line on what to do
5. **If the task is already done,** create it and then `update` with `status: completed`.
6. **Confirm** with the title and due date.

## If the call fails

- A `Dynamic Client Registration rejected (HTTP 404)` error means the Google Workspace MCP server is disconnected. Tell the user to run `/mcp` and reconnect `vmcp-srv-google_workspace`, then retry.
- Do not fall back to a todo file in the wiki or to CronCreate without asking. Say the task was not saved.

## Don'ts

- Don't create a calendar event for a plain to-do. If the user wants one too, use `calendar-reminder` as well.
- Don't write to `~/stone-zone/wiki/content/todo.typ`. By "todos" Stone means Google Calendar and Tasks.
- Don't delete tasks the user didn't ask to delete.
