Jira report bot

Checks the tickets of the active D53 sprint and posts a short report to our Discord channel.

What it scores

For every teammate:

Story points: SP done in the last 24 hours and in the sprint.
Checks (by code), each shown as passed / total:
description is filled
acceptance criteria (AC) are filled
story points are filled
Done tickets: all AC are ticked
Done tickets: not edited after Done (who, what and when)
Quality (by AI, Claude Haiku): how clear the description and AC are, 1–10. 9–10 is good. Tickets below 9 get a short tip on what to fix; the best tickets get a short reason why they are good.

The header shows the sprint name and the sprint day. If the AI is not available, the report is still posted with the code checks only.

Where it runs

GitHub Actions, workflow .github/workflows/jira-reports.yml:

on a schedule: every day at 00:17 Kyiv time (GitHub can start a scheduled run late),
by hand: Actions → Jira score → Run workflow. dry_run (on by default) only prints the report in the log and does not post it.

Secrets

Stored in the GitHub environment jira-bot (Settings → Environments), which only the main branch can use:

Secret
JIRA_EMAIL	e-mail of the Atlassian account	your Atlassian login
JIRA_TOKEN	Jira API token	id.atlassian.com → Security → API tokens
ANTHROPIC_API_KEY	key for the AI review	console.anthropic.com → API Keys
DISCORD_WEBHOOK_URL	where the report is posted	Discord channel → Edit Channel → Integrations → Webhooks

Run locally

PowerShell:

```powershell
$env:JIRA_EMAIL = "you@example.com"
$env:JIRA_TOKEN = "Jira token"
$env:ANTHROPIC_API_KEY = "Anthropic key"
$env:DRY_RUN = "true"
python bots/jira-report/bot.py
```

To post to Discord, also set DISCORD_WEBHOOK_URL and DRY_RUN = "false".
