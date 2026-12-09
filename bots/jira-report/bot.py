import base64
import json
import os
import re
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone

JIRA_URL = "https://district53.atlassian.net"
JQL = "project = D53 AND sprint in openSprints()"
SP_FIELD = "customfield_10016"
AC_FIELD = "customfield_10046"
SPRINT_FIELD = "customfield_10020"
MODEL = os.environ.get("LLM_MODEL", "claude-haiku-5-5")

GOOD_QUALITY = 9  # AI quality from 9 is "good"; 8 and lower is shown as a problem
EDIT_GRACE = timedelta(minutes=10)  # edits in the first minutes after Done are fine
# Changes that are not edits of the ticket text (board order, sprint move, status, PR links).
IGNORED_CHANGES = {"rank", "sprint", "status", "resolution", "remoteissuelink", "link", "workflow"}
DISCORD_LIMIT = 1900  # Discord allows 2000 characters per message

AI_PROMPT = """You review Jira tickets of a student DevOps team. For every ticket below, rate
the description and acceptance criteria (AC) from 1 to 10:
- 10: clear goal, clear scope, every AC can be checked with yes/no. Nothing to fix.
- 9: very good, only a tiny detail could be better.
- 5-8: understandable, but something is vague or missing.
- 1-4: empty, a template, or you can't start work from it.
If quality is 8 or lower, write in "fix" what to change. If quality is 9 or 10, write "fix": ""
and write in "good" why the ticket is good. Max 12 words each, simple English (B1).
Answer with JSON only:
[{{"key": "D53-1", "quality": 7, "fix": "...", "good": ""}}]

Tickets:
{tickets}"""


def call(url, headers, body=None):
    data = json.dumps(body).encode() if body else None
    headers = {"Content-Type": "application/json", "User-Agent": "DiscordBot (d53-jira-score, 1.0)", **headers}
    with urllib.request.urlopen(urllib.request.Request(url, data, headers), timeout=120) as resp:
        return json.load(resp)


def parse_time(value):
    """Jira times look like 2026-12-06T13:51:00.000+0200 (sprint dates end with Z)."""
    if not value:
        return None
    for pattern in ("%Y-%m-%dT%H:%M:%S.%f%z", "%Y-%m-%dT%H:%M:%S%z"):
        try:
            return datetime.strptime(value, pattern)  # noqa: DTZ007  both patterns have %z
        except ValueError:
            pass
    return None


def to_text(node):
    """Jira sends rich text as a tree (ADF). Turn it into plain text and keep the lines:
    every paragraph and list item on its own line, AC checkboxes as "- [x]" / "- [ ]"."""
    if not isinstance(node, dict):
        return str(node or "")
    kind = node.get("type")
    if kind == "text":
        return node.get("text", "")
    if kind == "hardBreak":
        return "\n"
    inner = "".join(to_text(child) for child in node.get("content", []))
    if kind == "taskItem":
        return f"- [{'x' if node.get('attrs', {}).get('state') == 'DONE' else ' '}] {inner.strip()}\n"
    if kind == "listItem":
        return f"- {inner.strip()}\n"
    if kind in ("paragraph", "heading", "codeBlock", "blockquote"):
        return inner.strip() + "\n"
    return inner


def count_ac(node):
    """Return (ticked, not ticked) checkboxes in the AC field."""
    if isinstance(node, dict):
        if node.get("type") == "taskItem":
            return (1, 0) if node.get("attrs", {}).get("state") == "DONE" else (0, 1)
        pairs = [count_ac(child) for child in node.get("content", [])]
        return sum(p[0] for p in pairs), sum(p[1] for p in pairs)
    return 0, 0


def edits_after_done(issue, resolved):
    """Edits of a Done ticket made after it was closed: [(time, who, [fields])]."""
    edits = []
    for history in issue.get("changelog", {}).get("histories", []):
        when = parse_time(history["created"])
        fields = [i["field"] for i in history["items"] if i["field"].lower() not in IGNORED_CHANGES]
        if fields and when > resolved + EDIT_GRACE:
            edits.append((when, (history.get("author") or {}).get("displayName", "someone"), fields))
    return sorted(edits)


def get_tickets():
    auth = base64.b64encode(f"{os.environ['JIRA_EMAIL']}:{os.environ['JIRA_TOKEN']}".encode()).decode()
    fields = f"summary,assignee,description,status,resolutiondate,{SP_FIELD},{AC_FIELD},{SPRINT_FIELD}"
    query = urllib.parse.urlencode({"jql": JQL, "maxResults": 100, "fields": fields, "expand": "changelog"})
    issues = call(f"{JIRA_URL}/rest/api/3/search/jql?{query}", {"Authorization": f"Basic {auth}"})["issues"]

    tickets = []
    for issue in issues:
        f = issue["fields"]
        done = f["status"]["statusCategory"]["key"] == "done"
        resolved = parse_time(f.get("resolutiondate"))
        ac_done, ac_todo = count_ac(f.get(AC_FIELD))
        sprint = next((s for s in f.get(SPRINT_FIELD) or [] if s.get("state") == "active"), {})
        tickets.append({
            "key": issue["key"],
            "person": (f.get("assignee") or {}).get("displayName", "Unassigned"),
            "summary": f.get("summary", ""),
            "description": to_text(f.get("description")).strip()[:800],
            "ac": to_text(f.get(AC_FIELD)).strip()[:800],
            "sp": f.get(SP_FIELD) or 0,
            "done": done,
            "resolved": resolved if done else None,
            "ac_done": ac_done,
            "ac_todo": ac_todo,
            "edits": edits_after_done(issue, resolved) if done and resolved else [],
            "sprint": sprint.get("name", ""),
            "sprint_start": parse_time(sprint.get("startDate")),
            "sprint_end": parse_time(sprint.get("endDate")),
        })
    return tickets


def edit_note(t):
    """Short text about the last edit after Done, e.g. "D53-111: SP by Mariia, Dec 9"."""
    when, who, fields = t["edits"][-1]
    return f"{t['key']}: {', '.join(fields[:2])} by {who}, {when:%b} {when.day}"


# The code checks: (name, which tickets it applies to, does the ticket pass?)
CHECKS = [
    ("- Description filled", lambda t: True, lambda t: bool(t["description"])),
    ("- AC filled", lambda t: True, lambda t: bool(t["ac"])),
    ("- SP filled", lambda t: True, lambda t: bool(t["sp"])),
    ("- All AC ticked in done ticket", lambda t: t["done"], lambda t: not t["ac_todo"]),
    ("- Not edited after Done", lambda t: t["done"], lambda t: not t["edits"]),
]


def ask_ai(tickets):
    """Return {key: {"quality", "fix", "good"}}. On any error return {} so the code checks are still posted."""
    short = [{k: t[k] for k in ("key", "summary", "description", "ac")} for t in tickets]
    body = {
        "model": MODEL,
        "max_tokens": 20000,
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
        result = {}
        for row in json.loads(match.group(0)):
            quality = max(1, min(10, int(row["quality"])))
            fix = (row.get("fix") or "").strip()
            if fix and quality >= GOOD_QUALITY:  # a ticket with something to fix is not "good"
                quality = GOOD_QUALITY - 1
            result[row["key"]] = {"quality": quality, "fix": fix, "good": (row.get("good") or "").strip()}
        return result
    except Exception as err:  # noqa: BLE001  the report without AI is still useful
        print(f"AI review failed: {err}")
        return {}


def sp_text(value):
    return f"{value:g}"


def checks_section(items):
    """Lines like "AC filled: 5/6 (D53-130)" and the checks score."""
    lines, passed_all, total_all = [], 0, 0
    for name, applies, passes in CHECKS:
        relevant = [t for t in items if applies(t)]
        if not relevant:
            lines.append(f"{name}: no Done tickets yet")
            continue
        failed = [t for t in relevant if not passes(t)]
        passed_all += len(relevant) - len(failed)
        total_all += len(relevant)
        line = f"{name}: {len(relevant) - len(failed)}/{len(relevant)}"
        if failed and "edited" in name:
            line += " (" + "; ".join(edit_note(t) for t in failed[:2]) + ")"
        elif failed:
            line += " (" + ", ".join(t["key"] for t in failed[:4]) + (", …" if len(failed) > 4 else "") + ")"
        lines.append(line)
    score = max(1, round(10 * passed_all / total_all)) if total_all else 10
    return f"{score}/10 ({passed_all} of {total_all} checks passed)", lines


def quality_section(items, ai):
    """Lines with the AI score of the weakest and the best tickets."""
    rated = [t for t in items if t["key"] in ai]
    if not rated:
        return "n/a", ["AI review is not available today"]
    score = round(sum(ai[t["key"]]["quality"] for t in rated) / len(rated))
    rated.sort(key=lambda t: ai[t["key"]]["quality"])
    weak = [t for t in rated if ai[t["key"]]["quality"] < GOOD_QUALITY]
    good = [t for t in reversed(rated) if ai[t["key"]]["quality"] >= GOOD_QUALITY]

    lines = []
    for t in weak:
        r = ai[t["key"]]
        lines.append(f"- {t['key']} ({r['quality']}/10): {r['fix'] or 'make the goal and AC clearer'}")
    if good:
        lines.append("Well-Written Tickets (and Why):")
    for t in good[:2]:
        r = ai[t["key"]]
        lines.append(f"- {t['key']} ({r['quality']}/10): {r['good'] or 'clear description and AC'}")
    if not weak:
        lines.append(f"- All {len(rated)} tickets are {GOOD_QUALITY}/10 or better")
    lines.append("-----------------------------------------------------------------------------------")
    return f"{score}/10", lines


def person_block(name, items, ai, since_24h, sprint_start):
    sp_day = sum(t["sp"] for t in items if t["resolved"] and t["resolved"] >= since_24h)
    sp_sprint = sum(t["sp"] for t in items if t["resolved"] and (not sprint_start or t["resolved"] >= sprint_start))
    sp_all = sum(t["sp"] for t in items)
    checks_score, check_lines = checks_section(items)
    quality_score, quality_lines = quality_section(items, ai)
    return "\n".join([
        f"### {name} · tickets: {len(items)}",
        f"SP done: {sp_text(sp_day)} in 24h · {sp_text(sp_sprint)} of {sp_text(sp_all)} this sprint",
        f"**Checks {checks_score}**",
        *check_lines,
        f"**Quality {quality_score}** (Average: how clear the description and AC are, 9-10 is very good)",
        *quality_lines,
    ])


def build_report(tickets, ai, now=None):
    now = now or datetime.now(timezone.utc)
    since_24h = now - timedelta(hours=24)
    sprint_start = next((t["sprint_start"] for t in tickets if t["sprint_start"]), None)
    sprint_name = next((t["sprint"] for t in tickets if t["sprint"]), "Sprint")

    people = {}
    for t in tickets:
        people.setdefault(t["person"], []).append(t)

    team_day = sum(t["sp"] for t in tickets if t["resolved"] and t["resolved"] >= since_24h)
    team_sprint = sum(t["sp"] for t in tickets if t["resolved"] and (not sprint_start or t["resolved"] >= sprint_start))
    sprint_end = next((t["sprint_end"] for t in tickets if t["sprint_end"]), None)
    title = f"## {sprint_name}"
    if sprint_start and sprint_end:
        # The sprint starts at midnight, so full days since the start give the day number.
        day = (now - sprint_start).days + 1
        title += f" · day {day} of {round((sprint_end - sprint_start) / timedelta(days=1))}"
    header = "\n".join([
        title + " · Jira ticket check",
        (f"Team SP done: **{sp_text(team_day)}** in 24h · **{sp_text(team_sprint)}** of "
         f"{sp_text(sum(t['sp'] for t in tickets))} this sprint"),
    ])
    return [header] + [person_block(name, items, ai, since_24h, sprint_start)
                       for name, items in sorted(people.items())]


def split_messages(blocks):
    """Join blocks into messages under the Discord limit; a block is split by lines only if it is too long."""
    messages, current = [], ""
    for block in blocks:
        for piece in [block] if len(block) <= DISCORD_LIMIT else block.splitlines():
            piece = piece[:DISCORD_LIMIT]
            candidate = f"{current}\n\n{piece}" if current else piece
            if len(candidate) > DISCORD_LIMIT:
                messages.append(current)
                candidate = piece
            current = candidate
    return messages + [current] if current else messages


def post_to_discord(messages):
    url = os.environ["DISCORD_WEBHOOK_URL"] + "?wait=true"  # wait=true: Discord answers with JSON
    for message in messages:
        call(url, {}, {"content": message, "allowed_mentions": {"parse": []}})


if __name__ == "__main__":
    sprint_tickets = get_tickets()
    report = split_messages(build_report(sprint_tickets, ask_ai(sprint_tickets)))
    for number, text in enumerate(report, 1):
        print(f"----- message {number}/{len(report)} ({len(text)} characters) -----\n{text}\n")
    if os.environ.get("DRY_RUN") != "true":
        post_to_discord(report)
