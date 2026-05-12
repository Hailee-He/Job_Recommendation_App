# JobRecApp - iOS Client

JobRecApp is a SwiftUI iOS capstone project for personalized job search. The app combines live USAJOBS postings, real seeded job links, Supabase authentication, Supabase database storage, favorites, and profile-based recommendations.

## Current feature set

- **Jobs tab**: displays a unified list from `public.jobs`, including refreshed USAJOBS rows and `REAL_SEED` job links.
- **For You tab**: ranks jobs with the Supabase `recommend_jobs` RPC and shows matched skills plus only the profile fields that actually match the job.
- **Favorites tab**: stores saved jobs in a separate `favorites` join table.
- **Profile tab**: lets users update skills, preferred categories, location preference, education level, major, and years of experience.
- **Job detail page**: shows a short description, key requirements, original job link, skills, and collapsible full requirements.

## Project layout

```text
JobRecApp/
├── App/
│   └── JobRecAppApp.swift
├── Config/
│   └── SupabaseConfig.swift
├── Models/
│   ├── Job.swift
│   ├── RecommendedJob.swift
│   ├── UserProfile.swift
│   └── AuthModels.swift
├── Services/
│   ├── SupabaseClient.swift
│   ├── AuthService.swift
│   ├── ProfileService.swift
│   ├── JobsService.swift
│   ├── FavoritesService.swift
│   └── LiveJobsService.swift
├── State/
│   ├── AppState.swift
│   └── JobStore.swift
└── Views/
    ├── Jobs/
    ├── Recommendations/
    ├── Favorites/
    ├── Profile/
    ├── Auth/
    └── Components/
```

## Setup

1. In Supabase SQL Editor, run these backend files in order:
   - `Backend/supabase/schema.sql`
   - `Backend/supabase/functions.sql`
   - `Backend/supabase/seed.sql`
2. Deploy the USAJOBS Edge Function:

   ```bash
   cd /path/to/JobRecApp
   supabase functions deploy search-usajobs
   ```

3. In Supabase, set Edge Function secrets:
   - `USAJOBS_API_KEY`
   - `USAJOBS_USER_AGENT`
   - `SERVICE_ROLE_KEY`
4. Open `JobRecApp/Config/SupabaseConfig.swift` and set the Supabase project URL and anon key.
5. Run the Xcode project on the iOS simulator.

> Do not commit Supabase service role keys or USAJOBS API keys. Keep secrets in Supabase Function secrets or a local `.env` file that is ignored by Git.

## Data flow

```text
SwiftUI Jobs tab
    ↓
LiveJobsService
    ↓
Supabase Edge Function: search-usajobs
    ↓
USAJOBS API
    ↓
Upsert into public.jobs
    ↓
JobsService.fetchAllJobs()
    ↓
Display USAJOBS + REAL_SEED jobs together
```

## Recommendation scoring

The Supabase RPC `public.recommend_jobs(p_limit)` reads the signed-in user through `auth.uid()` and compares the user profile against the `jobs` table.

```text
Score =
3 × matched skills
+ 3 × major match
+ 2 × education match
+ 2 × experience match
+ 1 × location match
+ 1 × category match
```

The RPC returns:

- `score`
- `matched_skills`
- `profile_matches`
- job fields including `key_requirements` and `job_url`

`profile_matches` only includes profile fields that actually match the job. For example:

```text
Profile: Master · Computer Science · 2+ years
Job matches CS: Profile match = Master · Computer Science · 2+ years
Job does not match Business: Profile match = Master · 2+ years
```

## Remote status

For USAJOBS postings, remote status is based on the structured `RemoteIndicator` field from the API. The app does not infer remote status from words like `telework`, because a job can say `Telework eligible: No`.

## Refresh behavior

The current app uses **on-demand refresh**:

- opening the Jobs tab can trigger a refresh,
- pull-to-refresh triggers a refresh,
- the For You page has a refresh button and also refreshes when the profile changes.

The app does not refresh USAJOBS data in the background after the app is fully closed. A future version could use Supabase scheduled functions or cron jobs.
