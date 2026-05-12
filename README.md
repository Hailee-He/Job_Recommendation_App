# JobRecApp

A SwiftUI iOS capstone project for personalized job recommendations. The app
combines live USAJOBS postings, curated real job links, Supabase auth, Supabase
Postgres storage, favorites, and profile-based recommendations.

> This is the public GitHub version of the project. All API keys, project URLs,
> and other secrets have been replaced with placeholders. Before running the
> app you must plug in your own Supabase project (see **Setup** below).

## Repository layout

```text
JobRecApp/                  # SwiftUI iOS app source
├── App/
├── Config/
│   └── SupabaseConfig.swift   ← put your Supabase URL + anon key here
├── Models/
├── Services/
├── State/
└── Views/

JobRecApp.xcodeproj/        # Xcode project

Backend/
├── .env.example            ← copy to Backend/.env and fill in real values
├── README.md               ← backend / Supabase setup notes
└── supabase/
    ├── schema.sql          # tables, indexes, RLS, profile trigger
    ├── functions.sql       # recommend_jobs(p_limit) RPC
    └── seed.sql            # 20 curated real-job rows

supabase/                   # Supabase CLI workspace
├── config.toml
└── functions/
    └── search-usajobs/     # Edge Function that calls the USAJOBS API
        ├── deno.json
        └── index.ts
```

## Required secrets / where they live

| Secret | Where to set it | Placeholder in this repo |
| --- | --- | --- |
| Supabase Project URL | `JobRecApp/Config/SupabaseConfig.swift` (iOS) and `Backend/.env` (local) | `YOUR_SUPABASE_PROJECT_URL` |
| Supabase **anon** key (publishable) | `JobRecApp/Config/SupabaseConfig.swift` and `Backend/.env` | `YOUR_SUPABASE_ANON_KEY` |
| Supabase **service role** key | `Backend/.env` (local) **and** Supabase Function secrets (`SERVICE_ROLE_KEY`) | `YOUR_SUPABASE_SERVICE_ROLE_KEY` |
| USAJOBS API key | Supabase Function secret `USAJOBS_API_KEY` | `your_usajobs_api_key` |
| USAJOBS user agent (email) | Supabase Function secret `USAJOBS_USER_AGENT` | `your_email_for_usajobs` |

⚠️ The **service role** key and the **USAJOBS** key are server-side only. Never
ship them inside the iOS bundle and never commit them to Git. Only the anon
(publishable) Supabase key is safe to embed in the iOS app, because Row Level
Security gates every row server-side.

## Setup

1. **Create a Supabase project** at <https://supabase.com>.

2. **Run the SQL files** in the Supabase SQL Editor, in this order:
   1. `Backend/supabase/schema.sql`
   2. `Backend/supabase/functions.sql`
   3. `Backend/supabase/seed.sql`

3. **Configure local backend env**:
   ```bash
   cp Backend/.env.example Backend/.env
   # then edit Backend/.env and paste in your real Supabase values
   ```

4. **Deploy the Edge Function**:
   ```bash
   cd /path/to/JobRecApp
   supabase functions deploy search-usajobs
   ```

5. **Set Edge Function secrets** (server-side, not in the iOS app):
   ```bash
   supabase secrets set USAJOBS_API_KEY="your_usajobs_api_key"
   supabase secrets set USAJOBS_USER_AGENT="your_email_for_usajobs"
   supabase secrets set SERVICE_ROLE_KEY="your_supabase_service_role_key"
   ```
   Get a USAJOBS key at <https://developer.usajobs.gov/APIRequest/Index>.

6. **Configure the iOS app**: open `JobRecApp/Config/SupabaseConfig.swift`
   and replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_KEY` with
   the values from your Supabase project (Dashboard → Project Settings → API).

7. **Build & run** the `JobRecApp` scheme in Xcode on the iOS simulator.

## Feature overview

- **Jobs tab** — unified list from `public.jobs` (USAJOBS + curated `REAL_SEED` rows).
- **For You tab** — ranks jobs via the Supabase `recommend_jobs` RPC, showing matched skills and the profile fields that actually match.
- **Favorites tab** — saved jobs per user, stored in a `favorites` join table.
- **Profile tab** — edit skills, preferred categories, location preference, education, major, years of experience.
- **Job detail** — short summary, key requirements, original job link, skills, and a collapsible full requirements section.

## Recommendation scoring

`public.recommend_jobs(p_limit)` reads the current user with `auth.uid()` and computes:

```text
Score =
  3 × matched skills
+ 3 × major match
+ 2 × education match
+ 2 × experience match
+ 1 × location match
+ 1 × category match
```

## Notes for graders

- The `Backend/_legacy_java/` folder contains earlier coursework code and is **not** used by the current build. It is kept for reference only.
- All hardcoded secrets in this repo are placeholders — the real Supabase keys, project ref, and USAJOBS key were stripped before publishing.
