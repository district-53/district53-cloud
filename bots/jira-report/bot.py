import base64
import json
import os
import re
import urllib.parse
import urllib.request

JIRA_URL = "https://district53.atlassian.net"
JQL = "project = D53 AND sprint in openSprints()"
SP_FIELD = "customfield_10016"
AC_FIELD = "customfield_10046"
MODEL = os.environ.get("LLM_MODEL", "claude-haiku-5-5")

AI_PROMPT = """You review Jira tickets of a student DevOps team. For every ticket below, rate
the description and acceptance criteria from 1 to 10:
- 9-10: clear goal, clear scope, AC can be checked (yes/no)
- 5-8: understandable, but something is vague or missing
- 1-4: empty, a template, or you can't start work from it
Then write what to fix in max 15 words, simple English. If nothing to fix, write "".
Answer with JSON only: [{{"key": "D53-1", "quality": 7, "fix": "..."}}]

Tickets:
{tickets}"""


def call(url, headers, body=None):
    data = json.dumps(body).encode() if body else None
    headers = {"Content-Type": "application/json", "User-Agent": "DiscordBot (d53-jira-score, 1.0)", **headers}
    with urllib.request.urlopen(urllib.request.Request(url, data, headers), timeout=90) as resp:
        return json.load(resp)


def to_text(node):
    """Jira sends rich text as a tree (ADF). Collect only the text from it."""
    if isinstance(node, dict):
        if node.get("type") == "text":
            return node.get("text", "")
        return " ".join(to_text(child) for child in node.get("content", []))
    return str(node or "")


def get_tickets():
    auth = base64.b64encode(f"{os.environ['JIRA_EMAIL']}:{os.environ['JIRA_TOKEN']}".encode()).decode()
    query = urllib.parse.urlencode({
        "jql": JQL, "maxResults": 100, "fields": f"summary,assignee,description,{SP_FIELD},{AC_FIELD}",
    })
    issues = call(f"{JIRA_URL}/rest/api/3/search/jql?{query}", {"Authorization": f"Basic {auth}"})["issues"]
    return [{
        "key": issue["key"],
        "person": (issue["fields"].get("assignee") or {}).get("displayName", "Unassigned"),
        "summary": issue["fields"].get("summary", ""),
        "description": to_text(issue["fields"].get("description")).strip()[:800],
        "ac": to_text(issue["fields"].get(AC_FIELD)).strip()[:800],
        "sp": issue["fields"].get(SP_FIELD),
    } for issue in issues]


def missing(t):
    """Names of the code checks this ticket fails."""
    return [name for name, value in (("description", t["description"]), ("AC", t["ac"]), ("SP", t["sp"]))
            if not value]


def ask_ai(tickets):
    """Return {key: (quality, fix)}. On any error return {} so the code checks are still posted."""
    short = [{k: t[k] for k in ("key", "summary", "description", "ac")} for t in tickets]
    body = {
        "model": MODEL,
        "max_tokens": 16000,
        "messages": [{"role": "user", "content": AI_PROMPT.format(tickets=json.dumps(short, ensure_ascii=False))}],
    }
    try:
        headers = {"x-api-key": os.environ["ANTHROPIC_API_KEY"], "anthropic-version": "2023-06-01"}
        response = call("https://api.anthropic.com/v1/messages", headers, body)
        answer = "".join(b.get("text", "") for b in response["content"] if b.get("type") == "text")
        match = re.search(r"\[.*\]", answer, re.DOTALL)
        if not match:
            print(f"AI answer has no JSON (stop_reason={response.get('stop_reason')}): {answer[:300]!r}")
            return {}
        rows = json.loads(match.group(0))
        return {row["key"]: (int(row["quality"]), row.get("fix", "")) for row in rows}
    except Exception as err:  # noqa: BLE001  the report without AI is still useful
        print(f"AI review failed: {err}")
        return {}


def build_report(tickets, ai):
    people = {}
    for t in tickets:
        people.setdefault(t["person"], []).append(t)

    def weakness(t):  # missing fields first, then the lowest AI quality
        return (-len(missing(t)), ai.get(t["key"], (10, ""))[0])

    lines = ["**📋 Jira ticket check**",
             "_fields = description, AC and story points are filled · quality = how clear they are (AI)_"]
    for name, items in sorted(people.items()):
        failed = sum(len(missing(t)) for t in items)
        fields = max(1, round(10 * (1 - failed / (3 * len(items)))))
        rated = [ai[t["key"]][0] for t in items if t["key"] in ai]
        quality = f"{round(sum(rated) / len(rated))}/10" if rated else "n/a"
        lines.append(f"\n**{name}** · fields {fields}/10 · quality {quality} · tickets: {len(items)}")

        weak = [t for t in sorted(items, key=weakness) if missing(t) or ai.get(t["key"], (10, ""))[0] < 8][:3]
        for t in weak:
            notes = [f"no {', '.join(missing(t))}"] if missing(t) else []
            if t["key"] in ai:
                score, fix = ai[t["key"]]
                notes.append(f"quality {score}/10" + (f": {fix}" if fix else ""))
            lines.append(f"• {t['key']}: {'; '.join(notes)}")
        if not weak:
            lines.append("✅ All good")
    return "\n".join(lines)


def post_to_discord(text):
    url = os.environ["DISCORD_WEBHOOK_URL"] + "?wait=true"  # wait=true: Discord answers with JSON
    message = ""
    for line in text.splitlines():  # Discord allows 2000 characters per message
        if len(message) + len(line) > 1900:
            call(url, {}, {"content": message, "allowed_mentions": {"parse": []}})
            message = ""
        message += line + "\n"
    call(url, {}, {"content": message, "allowed_mentions": {"parse": []}})


if __name__ == "__main__":
    sprint_tickets = get_tickets()
    report = build_report(sprint_tickets, ask_ai(sprint_tickets))
    print(report)
    if os.environ.get("DRY_RUN") != "true":
        post_to_discord(report)
