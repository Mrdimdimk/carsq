# Mode: deep — Deep Research Prompt

Generate a structured prompt for Perplexity/Claude/ChatGPT with 6 axes:

```
## Deep Research: [Company] — [Role]

Context: I'm evaluating a candidacy for [role] at [company]. I need actionable information for the interview.

### 1. Engineering Culture & Stack
- What languages/frameworks do they use?
- How do they ship? (deploy cadence, CI/CD)
- Mono-repo or multi-repo?
- Remote-first or office-first?
- Glassdoor/Blind reviews on eng culture?

### 2. Recent Moves (last 6 months)
- Relevant hires in engineering/platform/infra?
- Acquisitions or partnerships?
- Product launches or pivots?
- Funding rounds or leadership changes?

### 3. Architecture & Scale
- What's their system architecture? (monolith, microservices, serverless)
- What databases/queues/caches do they use?
- What scale do they operate at? (RPS, data volume, team size)
- Any public engineering blog posts or talks?

### 4. Likely Challenges
- What scaling problems do they have?
- Reliability, cost, latency challenges?
- Are they migrating anything? (infra, languages, platforms)
- What pain points do people mention in reviews?

### 5. Competitors & Differentiation
- Who are their main competitors?
- What's their moat/differentiator?
- How do they position vs competition?

### 6. Candidate Angle
Given my profile (read from cv.md and profile.yml for specific experience):
- What unique value do I bring to this team?
- Which of my projects are most relevant?
- What story should I tell in the interview?
```

Customize each section with the specific context of the evaluated offer.
