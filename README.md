# Musik & Erinnerungen — KOL

Responsive, mobile-first questionnaire, with 9 questions plus age group. Source: handwritten questionnaire (3 pages); repeated last number corrected to 9, spelling/punctuation normalized without changing meaning. Q4–8 apply only if Q3 = Ja. Q9 is available for everyone. Single choice; free texts optional. No names, email or gender fields for participants.

## Publish and connect

1. GitHub: Settings → Pages → Deploy from a branch → main / (root) → Save. Intended URL: https://danielbergmann-dev.github.io/Umfrage/ ; dashboard: ?admin=1.
2. Create a dedicated Supabase project in an EU region, after school approval. In SQL Editor run database.sql **once**. In Authentication, disable new-user signups and create the individual reviewer users with secure passwords. Run the commented allowlist INSERT for each actual reviewer email. Never put passwords in GitHub.
3. Edit config.js with Project URL and the public publishable key (legacy anon is also accepted). **Never use service_role or secret keys.** Set privacyContact, retention and privacyExtra to the school-approved text; only then set enabled=true. No responses can be stored via this UI before that.
4. Test with two separate devices: submit a dummy response, then sign into ?admin=1 and confirm counts match. Test Q3=Nein and Q3=Ja; verify unauthenticated GET /rest/v1/responses returns permission error and an authenticated but non-allowlisted account cannot read. Delete dummy responses in Supabase Table Editor before sharing. Check no actual responses appear in GitHub.
5. Check published link and distribute the QR code only once working. Do not send the admin URL to participants unnecessarily.

## Data handling
Public users may only insert validated response rows; only explicitly allowlisted authenticated reviewers can read. No anonymous select/update/delete. Reviewer sessions are in memory, and re-login is required after reload or expiry. Responses are submitted at the end, not saved incrementally; network failure keeps in-memory entries until retry, not after reload. UUID guards retry duplicates, not repeated participation. Public anonymous surveys can receive spam: before large-scale sharing consider an edge function with rate limits and bot protection. No tracking cookies or third-party fonts in this front end. Hosting/database services may process IP and technical logs; confirm school approval, privacy notice, retention, legal basis and rules for minors before collecting real responses. Avoid identifying free text. Treat exports as restricted. CSV export neutralizes formula-like values; dashboard uses textContent. Do not publish small subgroup free text externally. Set deletion date and actually delete data then. Backup and restore arrangements depend on Supabase plan.

## Analysis
All questions have counts/percentages, overall and by age. Conditional denominators include only Q3=Ja; optional free text has a response-rate chart and individual text. Filter age or question, export CSV, print to PDF, refresh from the central database. No generated or sample answers. Free text is for manual qualitative coding. 
Janata et al. (2007): https://pubmed.ncbi.nlm.nih.gov/17965981/ — 30% of song presentations elicited a memory, not directly comparable with our person-level Q3. Individual differences in MEAMs: https://doi.org/10.1177/10298649241288173 . No changes to the question content based on these studies. Convenience sample, no representative claims.
