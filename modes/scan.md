# Mode: scan — Portal Scanner (Offer Discovery)

Scans configured job portals, filters by title relevance, and adds new offers to the pipeline for later evaluation.

## Recommended Execution

Run as a subagent to avoid consuming main context:

```
Agent(
    subagent_type="general-purpose",
    prompt="[contents of this file + specific data]",
    run_in_background=True
)
```

## Configuration

Read `portals.yml` which contains:
- `search_queries`: List of WebSearch queries with `site:` filters per portal (broad discovery)
- `tracked_companies`: Specific companies with `careers_url` for direct navigation
- `title_filter`: Positive/negative/seniority_boost keywords for title filtering

## Discovery Strategy (3 levels)

### Level 1 — Direct Playwright (PRIMARY)

**For each company in `tracked_companies`:** Navigate to their `careers_url` with Playwright (`browser_navigate` + `browser_snapshot`), read ALL visible job listings, and extract title + URL for each one. This is the most reliable method because:
- Sees the page in real time (not cached Google results)
- Works with SPAs (Ashby, Lever, Workday)
- Detects new offers instantly
- Doesn't depend on Google indexing

**Every company MUST have `careers_url` in portals.yml.** If missing, search for it once, save it, and use in future scans.

### Level 2 — Greenhouse API (COMPLEMENTARY)

For Greenhouse companies, the JSON API (`boards-api.greenhouse.io/v1/boards/{slug}/jobs`) returns clean structured data. Use as a fast complement to Level 1 — faster than Playwright but only works with Greenhouse.

### Level 3 — WebSearch Queries (BROAD DISCOVERY)

The `search_queries` with `site:` filters cover portals broadly (all Ashby, all Greenhouse, etc.). Useful for discovering NEW companies not yet in `tracked_companies`, but results may be stale.

**Execution priority:**
1. Level 1: Playwright → all `tracked_companies` with `careers_url`
2. Level 2: API → all `tracked_companies` with `api:`
3. Level 3: WebSearch → all `search_queries` with `enabled: true`

Levels are additive — all run, results are merged and deduplicated.

## Workflow

1. **Read configuration**: `portals.yml`
2. **Read history**: `data/scan-history.tsv` → URLs already seen
3. **Read dedup sources**: `data/applications.md` + `data/pipeline.md`

4. **Level 1 — Playwright scan** (parallel in batches of 3-5):
   For each company in `tracked_companies` with `enabled: true` and `careers_url` defined:
   a. `browser_navigate` to the `careers_url`
   b. `browser_snapshot` to read all job listings
   c. If the page has filters/departments, navigate relevant sections
   d. For each job listing extract: `{title, url, company}`
   e. If the page paginates results, navigate additional pages
   f. Accumulate in candidate list
   g. If `careers_url` fails (404, redirect), try `scan_query` as fallback and note for URL update

5. **Level 2 — Greenhouse APIs** (parallel):
   For each company in `tracked_companies` with `api:` defined and `enabled: true`:
   a. WebFetch the API URL → JSON with job list
   b. For each job extract: `{title, url, company}`
   c. Accumulate in candidate list (dedup with Level 1)

6. **Level 3 — WebSearch queries** (parallel if possible):
   For each query in `search_queries` with `enabled: true`:
   a. Execute WebSearch with the defined `query`
   b. From each result extract: `{title, url, company}`
      - **title**: from the result title (before " @ " or " | ")
      - **url**: result URL
      - **company**: after " @ " in the title, or extract from domain/path
   c. Accumulate in candidate list (dedup with Level 1+2)

7. **Filter by title** using `title_filter` from `portals.yml`:
   - At least 1 keyword from `positive` must appear in the title (case-insensitive)
   - 0 keywords from `negative` must appear
   - `seniority_boost` keywords give priority but are not required

8. **Deduplicate** against 3 sources:
   - `scan-history.tsv` → exact URL already seen
   - `applications.md` → normalized company + role already evaluated
   - `pipeline.md` → exact URL already in pending or processed

9. **VERIFY each candidate offer is still active (MANDATORY)**:

   WebSearch results are often stale — vacancies closed months or years ago still appear in Google index. Every offer MUST be verified before adding to pipeline.

   **Verification method (in order of preference):**

   a. **Playwright** (preferred): `browser_navigate` to the offer URL → `browser_snapshot` → read the page content.
   b. **WebFetch** (fallback if Playwright unavailable): fetch the URL and read HTML content.

   **How to determine if a vacancy is ACTIVE:**
   - **ACTIVE** = page contains a job description (responsibilities/requirements/qualifications) AND an Apply button/link. Add to pipeline.
   - **CLOSED** = page explicitly says "closed", "no longer accepting", "this position has been filled", "expired", "removed", or redirects to a generic careers/404 page without a specific JD. Do NOT add.
   - **AMBIGUOUS** = page loads but content is unclear (heavy SPA, login required, CAPTCHA). Mark as `unverified` and add to pipeline with a note.

   **Signs of a closed vacancy:**
   - "This job is no longer available"
   - "Position closed" / "Listing expired"
   - "This role has been filled"
   - Redirect to company homepage or generic job board page
   - 404 / 410 HTTP status
   - Page shows only a navbar/footer with no JD content
   - Date on the posting is older than 90 days with no "still accepting" indicator

   **Execution:** verify in batches of 5-10 (parallel). For each batch, navigate to each URL, snapshot, classify as active/closed/ambiguous.

   **Performance note:** This step is slower but critical. A pipeline full of dead links wastes more time than the verification takes.

10. **For each VERIFIED ACTIVE offer**:
    a. Add to `pipeline.md` "Pending" section: `- [ ] {url} | {company} | {title}`
    b. Register in `scan-history.tsv`: `{url}\t{date}\t{query_name}\t{title}\t{company}\tadded`

11. **For each VERIFIED CLOSED offer**: register in `scan-history.tsv` with status `skipped_closed`
12. **For each AMBIGUOUS offer**: add to pipeline with `(unverified)` tag: `- [ ] {url} | {company} | {title} (unverified)`
13. **Offers filtered by title**: register in `scan-history.tsv` with status `skipped_title`
14. **Duplicate offers**: register with status `skipped_dup`

## Title and Company Extraction from WebSearch Results

WebSearch results come in format: `"Job Title @ Company"` or `"Job Title | Company"` or `"Job Title — Company"`.

Extraction patterns by portal:
- **Ashby**: `"Senior Backend Engineer (Remote) @ EverCo"` → title: `Senior Backend Engineer`, company: `EverCo`
- **Greenhouse**: `"Backend Engineer at Anthropic"` → title: `Backend Engineer`, company: `Anthropic`
- **Lever**: `"Platform Engineer - Infrastructure @ Temporal"` → title: `Platform Engineer - Infrastructure`, company: `Temporal`

Generic regex: `(.+?)(?:\s*[@|—–-]\s*|\s+at\s+)(.+?)$`

## Private URLs

If a non-publicly-accessible URL is found:
1. Save the JD to `jds/{company}-{role-slug}.md`
2. Add to pipeline.md as: `- [ ] local:jds/{company}-{role-slug}.md | {company} | {title}`

## Scan History

`data/scan-history.tsv` tracks ALL URLs seen:

```
url	first_seen	portal	title	company	status
https://...	2026-02-10	Ashby — Backend	Backend Eng	Acme	added
https://...	2026-02-10	Greenhouse — SA	Junior Dev	BigCo	skipped_title
https://...	2026-02-10	Ashby — Platform	Platform Eng	OldCo	skipped_dup
```

## JSON Session Log (MANDATORY)

**Every scan session MUST write a JSON log** to `data/scan-logs/scan-{YYYY-MM-DD}T{HH-mm-ss}.json`.

Use the Write tool to create the file. Structure:

```json
{
  "scan_date": "2026-04-06T14:30:00",
  "queries_executed": 21,
  "total_found": 74,
  "filtered_relevant": 67,
  "verified_active": 42,
  "verified_closed": 20,
  "verified_ambiguous": 5,
  "skipped_title": 5,
  "skipped_dup": 2,
  "added_to_pipeline": 42,
  "sources": {
    "greenhouse_api": { "queried": 5, "found": 2 },
    "websearch": { "queried": 16, "found": 72 }
  },
  "offers": [
    {
      "url": "https://...",
      "company": "Vodeno",
      "title": "QA Lead",
      "source": "justjoin.it",
      "location": "Warsaw",
      "seniority_boost": true,
      "status": "added"
    }
  ],
  "skipped": [
    {
      "url": "https://...",
      "company": "DualEntry",
      "title": "Senior QA Engineer",
      "source": "justjoin.it",
      "reason": "skipped_title",
      "detail": "US-only"
    }
  ],
  "errors": [
    {
      "source": "nofluffjobs.com",
      "error": "No indexed results via site: operator"
    }
  ]
}
```

**Fields per offer:**
- `url` — direct link to job posting
- `company` — company name
- `title` — job title as found
- `source` — portal/query name that found it
- `location` — city/country/remote if detectable, otherwise `"unknown"`
- `seniority_boost` — true if title contains Senior/Staff/Lead/Head/Principal/Director
- `verified` — `"active"`, `"closed"`, or `"ambiguous"` (MANDATORY for all offers)
- `verified_detail` — human-readable reason (e.g., "Apply button present", "Position filled 2023", "404")
- `status` — `"added"`, `"skipped_title"`, `"skipped_dup"`, or `"skipped_closed"`

**Filename uses local time** (CET) in ISO format with dashes instead of colons: `scan-2026-04-06T14-30-00.json`

## Output Summary

After writing the JSON log, also print a human-readable summary:

```
Portal Scan — {YYYY-MM-DD}
━━━━━━━━━━━━━━━━━━━━━━━━━━
Queries executed: N
Offers found: N total
Filtered by title: N relevant
Verified active: N
Verified closed: N (removed — stale/expired)
Verified ambiguous: N (added as unverified)
Duplicates: N (already evaluated or in pipeline)
New added to pipeline.md: N
Session log: data/scan-logs/scan-{timestamp}.json

  + {company} | {title} | {query_name}
  ...

  CLOSED:
  x {company} | {title} | reason (e.g., "Position filled", "404")
  ...

→ Run /career-ops pipeline to evaluate the new offers.
```

## careers_url Management

Every company in `tracked_companies` must have `careers_url` — the direct URL to their job listings page. This avoids searching for it every time.

**Known patterns by platform:**
- **Ashby:** `https://jobs.ashbyhq.com/{slug}`
- **Greenhouse:** `https://job-boards.greenhouse.io/{slug}` or `https://job-boards.eu.greenhouse.io/{slug}`
- **Lever:** `https://jobs.lever.co/{slug}`
- **Custom:** The company's own URL (e.g., `https://company.com/careers`)

**If `careers_url` doesn't exist** for a company:
1. Try the known platform pattern
2. If it fails, do a quick WebSearch: `"{company}" careers jobs`
3. Navigate with Playwright to confirm it works
4. **Save the found URL to portals.yml** for future scans

**If `careers_url` returns 404 or redirect:**
1. Note in the output summary
2. Try scan_query as fallback
3. Mark for manual update

## portals.yml Maintenance

- **ALWAYS save `careers_url`** when adding a new company
- Add new queries as interesting portals or roles are discovered
- Disable queries with `enabled: false` if they generate too much noise
- Adjust filter keywords as target roles evolve
- Add companies to `tracked_companies` when close tracking is needed
- Verify `careers_url` periodically — companies change ATS platforms
