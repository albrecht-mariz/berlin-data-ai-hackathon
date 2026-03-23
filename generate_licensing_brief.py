"""
generate_licensing_brief.py
Generates a static HTML "Licensing Brief" micro-site from mart_licensing_briefs.

Usage:
    python generate_licensing_brief.py --connection hackathon --team 1 --out brief.html

Requirements:
    - snow CLI on PATH (uv tool install snowflake-cli)
    - mart_licensing_briefs must have been run via dbt
"""

import argparse
import json
import subprocess
import sys
from datetime import date

HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>JustWatch Licensing Intelligence Brief</title>
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  body {{ font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
          background: #0a0a0f; color: #e8e8f0; min-height: 100vh; }}
  header {{ background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-bottom: 1px solid #ff6b35; padding: 2rem 3rem; }}
  header h1 {{ font-size: 2rem; font-weight: 700; color: #ff6b35; }}
  header p {{ color: #888; margin-top: 0.4rem; font-size: 0.95rem; }}
  .meta {{ display: flex; gap: 2rem; margin-top: 1rem; }}
  .meta span {{ font-size: 0.85rem; color: #aaa; }}
  .meta strong {{ color: #fff; }}
  .filters {{ display: flex; gap: 0.75rem; padding: 1.5rem 3rem;
              background: #111; border-bottom: 1px solid #222; flex-wrap: wrap; }}
  .filter-btn {{ background: #1e1e2e; border: 1px solid #333; color: #aaa;
                 padding: 0.4rem 1rem; border-radius: 20px; cursor: pointer;
                 font-size: 0.85rem; transition: all 0.2s; }}
  .filter-btn:hover, .filter-btn.active {{ background: #ff6b35; border-color: #ff6b35; color: #fff; }}
  .grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
           gap: 1.25rem; padding: 2rem 3rem; }}
  .card {{ background: #13131f; border: 1px solid #222; border-radius: 12px;
           padding: 1.25rem; transition: border-color 0.2s; }}
  .card:hover {{ border-color: #ff6b35; }}
  .card-header {{ display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.75rem; }}
  .title {{ font-size: 1.05rem; font-weight: 600; color: #fff; flex: 1; margin-right: 0.5rem; }}
  .badge {{ font-size: 0.7rem; font-weight: 700; padding: 0.2rem 0.6rem;
            border-radius: 4px; white-space: nowrap; text-transform: uppercase; letter-spacing: 0.05em; }}
  .badge-AVOD {{ background: #1a3a2a; color: #4ade80; border: 1px solid #4ade80; }}
  .badge-TVOD {{ background: #1a2a3a; color: #60a5fa; border: 1px solid #60a5fa; }}
  .badge-BOTH {{ background: #2a1a3a; color: #c084fc; border: 1px solid #c084fc; }}
  .badge-UNDERSERVED {{ background: #3a2a1a; color: #fb923c; border: 1px solid #fb923c; }}
  .meta-row {{ display: flex; gap: 1rem; margin-bottom: 0.75rem; flex-wrap: wrap; }}
  .chip {{ font-size: 0.78rem; color: #888; background: #1e1e2e; padding: 0.15rem 0.6rem;
           border-radius: 4px; }}
  .chip strong {{ color: #ddd; }}
  .rationale {{ font-size: 0.88rem; color: #bbb; line-height: 1.5;
                border-left: 3px solid #ff6b35; padding-left: 0.75rem;
                margin-top: 0.75rem; font-style: italic; }}
  .scores {{ display: flex; gap: 0.75rem; margin-top: 0.9rem; }}
  .score-item {{ flex: 1; background: #0d0d1a; border-radius: 6px; padding: 0.5rem;
                 text-align: center; }}
  .score-label {{ font-size: 0.7rem; color: #666; text-transform: uppercase;
                  letter-spacing: 0.05em; margin-bottom: 0.2rem; }}
  .score-value {{ font-size: 1.1rem; font-weight: 700; color: #ff6b35; }}
  footer {{ text-align: center; padding: 2rem; color: #444; font-size: 0.8rem;
            border-top: 1px solid #1a1a1a; }}
  .hidden {{ display: none !important; }}
</style>
</head>
<body>
<header>
  <h1>JustWatch Licensing Intelligence</h1>
  <p>Data-driven content acquisition candidates — powered by JustWatch behavioral signals &amp; Snowflake Cortex</p>
  <div class="meta">
    <span>Generated: <strong>{date}</strong></span>
    <span>Titles analyzed: <strong>{total_titles}</strong></span>
    <span>Source: <strong>mart_licensing_briefs (dbt + Snowflake)</strong></span>
  </div>
</header>

<div class="filters">
  <span style="color:#666; font-size:0.85rem; line-height:2;">Filter:</span>
  <button class="filter-btn active" onclick="filter('ALL')">All</button>
  <button class="filter-btn" onclick="filter('AVOD')">AVOD</button>
  <button class="filter-btn" onclick="filter('TVOD')">TVOD</button>
  <button class="filter-btn" onclick="filter('BOTH')">Both</button>
  <button class="filter-btn" onclick="filter('UNDERSERVED')">Underserved</button>
</div>

<div class="grid" id="grid">
{cards}
</div>

<footer>
  JustWatch Licensing Intelligence &mdash; Berlin Data &amp; AI Hackathon 2026 &mdash;
  Built with dbt + Snowflake Cortex + JustWatch behavioral data
</footer>

<script>
function filter(type) {{
  document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
  event.target.classList.add('active');
  document.querySelectorAll('.card').forEach(card => {{
    if (type === 'ALL' || card.dataset.type === type) {{
      card.classList.remove('hidden');
    }} else {{
      card.classList.add('hidden');
    }}
  }});
}}
</script>
</body>
</html>"""

CARD_TEMPLATE = """
  <div class="card" data-type="{rec_type}">
    <div class="card-header">
      <div class="title">{title} <span style="color:#555; font-size:0.85rem;">({year})</span></div>
      <span class="badge badge-{rec_type}">{rec_type}</span>
    </div>
    <div class="meta-row">
      <span class="chip">{object_type}</span>
      <span class="chip">IMDb <strong>{imdb_score}</strong></span>
      <span class="chip"><strong>{markets}</strong> markets</span>
      <span class="chip"><strong>{users}</strong> users</span>
    </div>
    <div class="rationale">{rationale}</div>
    <div class="scores">
      <div class="score-item">
        <div class="score-label">Priority</div>
        <div class="score-value">{priority}</div>
      </div>
      <div class="score-item">
        <div class="score-label">AVOD</div>
        <div class="score-value">{avod}</div>
      </div>
      <div class="score-item">
        <div class="score-label">TVOD</div>
        <div class="score-value">{tvod}</div>
      </div>
    </div>
  </div>"""


def run_snow(query: str, connection: str, database: str) -> list[dict]:
    cmd = [
        "snow", "sql",
        "-q", f"USE DATABASE {database}; {query}",
        "-c", connection,
        "--format", "json",
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Error running snow sql:\n{result.stderr}", file=sys.stderr)
        sys.exit(1)
    # snow returns a JSON array; strip any leading USE statement result
    raw = result.stdout.strip()
    parsed = json.loads(raw)
    # if snow returns list of result sets (USE + SELECT), take the last one
    if isinstance(parsed, list) and len(parsed) > 0:
        if isinstance(parsed[0], list):
            return parsed[-1]
        return parsed
    return []


def build_cards(rows: list[dict]) -> str:
    cards = []
    for row in rows:
        rationale = (row.get("LICENSING_RATIONALE") or "No AI rationale available.").strip().strip('"')
        card = CARD_TEMPLATE.format(
            title=row.get("TITLE", "Unknown"),
            year=row.get("RELEASE_YEAR", "—"),
            rec_type=row.get("RECOMMENDATION_TYPE", "AVOD"),
            object_type=row.get("OBJECT_TYPE", "movie").capitalize(),
            imdb_score=row.get("IMDB_SCORE") or "—",
            markets=row.get("CROSS_MARKET_REACH", 0),
            users=f"{int(row.get('UNIQUE_USERS', 0)):,}",
            rationale=rationale,
            priority=row.get("OVERALL_PRIORITY_SCORE", "—"),
            avod=row.get("AVOD_PRIORITY_SCORE", "—"),
            tvod=row.get("TVOD_PRIORITY_SCORE", "—"),
        )
        cards.append(card)
    return "\n".join(cards)


def main():
    parser = argparse.ArgumentParser(description="Generate JustWatch Licensing Brief HTML")
    parser.add_argument("--connection", default="hackathon", help="snow CLI connection name")
    parser.add_argument("--team", required=True, help="Team number (e.g. 1)")
    parser.add_argument("--out", default="licensing_brief.html", help="Output HTML file")
    parser.add_argument("--schema", default="marts", help="dbt marts schema name")
    args = parser.parse_args()

    database = f"DB_TEAM_{args.team}"
    table = f"{args.schema}.mart_licensing_briefs"

    print(f"Fetching data from {database}.{table}...")
    query = f"""
        SELECT
            title,
            object_type,
            release_year,
            imdb_score,
            recommendation_type,
            overall_priority_score,
            avod_priority_score,
            tvod_priority_score,
            cross_market_reach,
            unique_users,
            licensing_rationale
        FROM {table}
        ORDER BY overall_priority_score DESC
    """

    rows = run_snow(query, args.connection, database)
    if not rows:
        print("No rows returned. Did you run `dbt run --select mart_licensing_briefs`?", file=sys.stderr)
        sys.exit(1)

    print(f"Generating brief for {len(rows)} titles...")
    cards = build_cards(rows)
    html = HTML_TEMPLATE.format(
        date=date.today().strftime("%B %d, %Y"),
        total_titles=len(rows),
        cards=cards,
    )

    with open(args.out, "w", encoding="utf-8") as f:
        f.write(html)

    print(f"Done! Open: {args.out}")


if __name__ == "__main__":
    main()
