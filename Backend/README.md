# JobRecApp - Supabase Backend

This backend uses Supabase instead of a custom server. Supabase provides authentication, Postgres tables, Row Level Security, the `recommend_jobs` RPC, and an Edge Function for USAJOBS API integration.

## Backend files

```text
Backend/supabase/
├── schema.sql      # tables, indexes, RLS policies, profile trigger
├── functions.sql   # public.recommend_jobs(p_limit) RPC
└── seed.sql        # REAL_SEED job links used for richer demo data

supabase/functions/search-usajobs/
└── index.ts        # Edge Function that calls USAJOBS and upserts jobs
```

## Tables

### profiles

Stores the user profile used for matching:

- `id`
- `full_name`
- `skills`
- `preferred_categories`
- `location_preference`
- `education_level`
- `years_experience`
- `major`

### jobs

Stores both live USAJOBS postings and seeded real job links:

- `source`
- `external_id`
- `title`
- `company`
- `location`
- `category`
- `description`
- `requirements`
- `skills`
- `key_requirements`
- `is_remote`
- `posted_at`
- `job_url`

### favorites

Stores saved jobs per user:

- `user_id`
- `job_id`
- `created_at`

## Setup order

Run these files in Supabase SQL Editor:

```text
1. Backend/supabase/schema.sql
2. Backend/supabase/functions.sql
3. Backend/supabase/seed.sql
```

Then deploy the Edge Function:

```bash
cd /path/to/JobRecApp
supabase functions deploy search-usajobs
```

Set Function secrets:

```bash
supabase secrets set USAJOBS_API_KEY="your_usajobs_key"
supabase secrets set USAJOBS_USER_AGENT="your_email"
supabase secrets set SERVICE_ROLE_KEY="your_supabase_service_role_key"
```

Do not store these real values in Git or submit them in the project zip.

## Recommendation algorithm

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

It returns:

- regular job fields,
- `matched_skills`,
- `profile_matches`,
- `score`.

`profile_matches` contains the actual matched profile values, not the entire profile. Example:

```text
Master · Computer Science · 2+ years
```

If the job does not match the user's major, the major is not included.

## Job data sources

- **USAJOBS**: fetched on demand through the `search-usajobs` Edge Function and upserted into `public.jobs`.
- **REAL_SEED**: 20 curated real job links inserted by `seed.sql` for richer and more stable demos.

## Refresh behavior

The app uses on-demand refresh. It does not run background updates while fully closed. A future improvement could add Supabase scheduled functions to refresh USAJOBS periodically.
