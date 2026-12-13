---
name: calendar-reminder
description: Create reminders as events on Stone's Google Calendar instead of session cron jobs. Trigger when the user says "remind me", "add to my calendar", "put this on my calendar", or asks for a task to be scheduled for a date or time.
---

# Calendar reminder

Reminders go on Google Calendar, not in CronCreate. Cron jobs only fire while Claude Code is open and idle, and they are lost when the session ends. The calendar is the user's source of truth.

## Steps

1. **Get the details.** Need a title, a date, and a start time. If the time is missing, ask one question. Default duration is 15 minutes for a reminder.
2. **Load the tool.** Use ToolSearch with `select:mcp__vmcp-srv-google_workspace__manage_event`.
3. **Create the event** with `manage_event`:
   - `action`: `create`
   - `summary`: short, starts with a verb (e.g., "Send Slack thank-yous for Sally Beauty onsite")
   - `start_time` / `end_time`: RFC3339 without offset, e.g. `2026-11-04T09:00:00`
   - `timezone`: `America/Chicago`
   - `description`: one line saying what to do
   - `use_default_reminders`: `true`
4. **Confirm** with the event title and time. Do not send invites to other people unless asked.

## If the call fails

- A `Dynamic Client Registration rejected (HTTP 404)` error means the Google Workspace MCP server is disconnected. Tell the user to run `/mcp` and reconnect `vmcp-srv-google_workspace`, then retry.
- Do not fall back to CronCreate without asking. Say the reminder was not saved to the calendar.

## Don'ts

- Don't use CronCreate for reminders the user wants to keep.
- Don't create recurring events unless asked. If asked, use `recurrence` with an RRULE.
