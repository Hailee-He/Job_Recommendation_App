-- ============================================================================
-- JobRecApp - Recommendation RPC
--
-- Run this AFTER schema.sql.
--
-- This file reflects the live function on the linked Supabase project
-- (project ref: YOUR_SUPABASE_PROJECT_REF).
--
-- Scoring formula (matches PPT slide 7):
--   score = 3 * |skills ∩ user.skills|
--         + 3 * (1 if major matches else 0)
--         + 2 * (1 if education matches else 0)
--         + 2 * (1 if experience matches else 0)
--         + 1 * (1 if location matches else 0)
--         + 1 * (1 if category matches else 0)
--
-- Returns matched_skills + profile_matches so the iOS app can render the
-- "why this job?" explanation without an extra round-trip.
-- ============================================================================

drop function if exists public.recommend_jobs(int);

create function public.recommend_jobs(p_limit int default 10)
returns table (
    id               uuid,
    title            text,
    company          text,
    location         text,
    category         text,
    description      text,
    requirements     text[],
    skills           text[],
    key_requirements text[],
    is_remote        boolean,
    posted_at        timestamptz,
    job_url          text,
    score            int,
    matched_skills   text[],
    profile_matches  text[]
)
language plpgsql
security definer
set search_path = public
as $$
declare
    v_user_id          uuid := auth.uid();
    v_skills           text[];
    v_categories       text[];
    v_location         text;
    v_education_level  text;
    v_years_exp        int;
    v_major            text;
begin
    if v_user_id is null then
        raise exception 'not authenticated';
    end if;

    select
        p.skills,
        p.preferred_categories,
        p.location_preference,
        p.education_level,
        p.years_experience,
        p.major
    into
        v_skills,
        v_categories,
        v_location,
        v_education_level,
        v_years_exp,
        v_major
    from public.profiles p
    where p.id = v_user_id;

    v_skills          := coalesce(v_skills, '{}');
    v_categories      := coalesce(v_categories, '{}');
    v_location        := lower(trim(coalesce(v_location, '')));
    v_education_level := lower(trim(coalesce(v_education_level, '')));
    v_years_exp       := coalesce(v_years_exp, 0);
    v_major           := lower(trim(coalesce(v_major, '')));

    return query
    with base as (
        select
            j.*,
            lower(
                coalesce(j.title, '') || ' ' ||
                coalesce(j.company, '') || ' ' ||
                coalesce(j.category, '') || ' ' ||
                coalesce(j.location, '') || ' ' ||
                coalesce(j.description, '') || ' ' ||
                array_to_string(coalesce(j.requirements, '{}'), ' ') || ' ' ||
                array_to_string(coalesce(j.skills, '{}'), ' ') || ' ' ||
                array_to_string(coalesce(j.key_requirements, '{}'), ' ')
            ) as job_text
        from public.jobs j
    ),

    scored as (
        select
            b.*,

            -- Skill match: user profile skills vs job skills
            array(
                select s
                from unnest(coalesce(b.skills, '{}')) s
                where lower(trim(s)) = any (
                    select lower(trim(x))
                    from unnest(v_skills) x
                )
            ) as matched,

            -- Category match (fuzzy)
            -- The user types preferred_categories as a free-form list like
            -- "Engineering, Data, Cybersecurity". Job categories in the
            -- seed dataset are more specific ("software engineering",
            -- "data engineering", "machine learning"). We match if either
            -- side is a substring of the other so "Engineering" still
            -- counts as a match for "software engineering".
            case
                when exists (
                    select 1
                    from unnest(v_categories) x
                    where length(trim(x)) > 0
                      and (
                            lower(trim(b.category)) like '%' || lower(trim(x)) || '%'
                         or lower(trim(x))          like '%' || lower(trim(b.category)) || '%'
                      )
                )
                then 1
                else 0
            end as cat_match,

            -- Location match
            case
                when v_location = 'remote' and b.is_remote then 1
                when v_location <> '' and lower(coalesce(b.location, '')) like '%' || v_location || '%' then 1
                else 0
            end as loc_match,

            -- Education match
            case
                -- PhD user matches PhD / doctoral jobs
                when (
                    b.job_text like '%ph.d%' or
                    b.job_text like '%phd%' or
                    b.job_text like '%doctoral%'
                )
                and v_education_level in ('phd', 'ph.d', 'doctorate')
                then 1

                -- Master or PhD user matches master / graduate jobs
                when (
                    b.job_text like '%master%' or
                    b.job_text like '%graduate%'
                )
                and v_education_level in ('master', 'phd', 'ph.d', 'doctorate')
                then 1

                -- Bachelor, Master, or PhD user matches bachelor / degree jobs
                when (
                    b.job_text like '%bachelor%' or
                    b.job_text like '%degree%' or
                    b.job_text like '%4-year course%' or
                    b.job_text like '%four-year course%'
                )
                and v_education_level in ('bachelor', 'master', 'phd', 'ph.d', 'doctorate')
                then 1

                else 0
            end as education_match,

            -- Experience match
            case
                when (
                    b.job_text like '%5 years%' or
                    b.job_text like '%five years%' or
                    b.job_text like '%5-year%'
                )
                and v_years_exp >= 5
                then 1

                when (
                    b.job_text like '%4 years%' or
                    b.job_text like '%four years%' or
                    b.job_text like '%4-year%'
                )
                and v_years_exp >= 4
                then 1

                when (
                    b.job_text like '%3 years%' or
                    b.job_text like '%three years%' or
                    b.job_text like '%3 full years%' or
                    b.job_text like '%3-year%'
                )
                and v_years_exp >= 3
                then 1

                when (
                    b.job_text like '%2 years%' or
                    b.job_text like '%two years%' or
                    b.job_text like '%2-year%'
                )
                and v_years_exp >= 2
                then 1

                when (
                    b.job_text like '%1 year%' or
                    b.job_text like '%one year%' or
                    b.job_text like '%1-year%' or
                    b.job_text like '%52 weeks%' or
                    b.job_text like '%specialized experience%' or
                    b.job_text like '%specialized work experience%'
                )
                and v_years_exp >= 1
                then 1

                else 0
            end as experience_match,

            -- Major match
            case
                -- First: exact match with extracted job skills.
                when v_major <> ''
                     and exists (
                        select 1
                        from unnest(coalesce(b.skills, '{}')) skill
                        where lower(trim(skill)) = v_major
                     )
                then 1

                -- Computer Science
                when v_major = 'computer science'
                     and (
                        b.job_text like '%computer science%' or
                        b.job_text like '%software%' or
                        b.job_text like '%programming%' or
                        b.job_text like '%computer systems%' or
                        b.job_text like '%computer specialist%' or
                        b.job_text like '%information technology%'
                     )
                then 1

                -- Engineering
                when v_major = 'engineering'
                     and (
                        b.job_text like '%engineering%' or
                        b.job_text like '%engineer%' or
                        b.job_text like '%technical%'
                     )
                then 1

                -- Data Science
                when v_major = 'data science'
                     and (
                        b.job_text like '%data science%' or
                        b.job_text like '%data analysis%' or
                        b.job_text like '%analytics%' or
                        b.job_text like '%statistical%'
                     )
                then 1

                -- Mathematics
                when v_major = 'mathematics'
                     and (
                        b.job_text like '%mathematics%' or
                        b.job_text like '%math%' or
                        b.job_text like '%statistics%' or
                        b.job_text like '%calculus%'
                     )
                then 1

                -- Information Systems
                when v_major = 'information systems'
                     and (
                        b.job_text like '%information systems%' or
                        b.job_text like '%computer systems%' or
                        b.job_text like '%systems analyst%'
                     )
                then 1

                -- Business: strict only.
                -- Important: do NOT match plain "administration" -- it would
                -- false-match "Federal Aviation Administration". Same reason
                -- we avoid bare "management".
                when v_major = 'business'
                     and (
                        b.job_text like '%business analyst%' or
                        b.job_text like '%business degree%' or
                        b.job_text like '%business major%' or
                        b.job_text like '%finance%' or
                        b.job_text like '%accounting%' or
                        b.job_text like '%marketing%' or
                        b.job_text like '%economics%'
                     )
                then 1

                else 0
            end as major_match

        from base b
    ),

    final_scored as (
        select
            s.*,

            -- Only show profile fields that actually matched this job.
            array_remove(array[
                case
                    when s.education_match = 1 then
                        case
                            when v_education_level in ('phd', 'ph.d', 'doctorate') then 'PhD'
                            when v_education_level = 'master' then 'Master'
                            when v_education_level = 'bachelor' then 'Bachelor'
                            else initcap(v_education_level)
                        end
                end,

                case
                    when s.major_match = 1 then
                        case
                            when v_major = 'computer science' then 'Computer Science'
                            when v_major = 'data science' then 'Data Science'
                            when v_major = 'information systems' then 'Information Systems'
                            when v_major = 'engineering' then 'Engineering'
                            when v_major = 'mathematics' then 'Mathematics'
                            when v_major = 'business' then 'Business'
                            else initcap(v_major)
                        end
                end,

                case
                    when s.experience_match = 1 then
                        case
                            when v_years_exp <= 0 then 'Entry level'
                            when v_years_exp = 1 then '1+ year'
                            else v_years_exp::text || '+ years'
                        end
                end,

                case
                    when s.loc_match = 1 and v_location = 'remote' then 'Remote'
                    when s.loc_match = 1 and v_location <> '' then initcap(v_location)
                end
            ], null) as profile_matches,

            (
                cardinality(s.matched) * 3
                + s.education_match * 2
                + s.experience_match * 2
                + s.major_match * 3
                + s.loc_match * 1
                + s.cat_match * 1
            )::int as final_score

        from scored s
    )

    select
        f.id,
        f.title,
        f.company,
        f.location,
        f.category,
        f.description,
        f.requirements,
        f.skills,
        f.key_requirements,
        f.is_remote,
        f.posted_at,
        f.job_url,
        f.final_score as score,
        f.matched as matched_skills,
        f.profile_matches
    from final_scored f
    where f.final_score > 0
    order by f.final_score desc, f.posted_at desc
    limit p_limit;
end;
$$;

grant execute on function public.recommend_jobs(int) to authenticated;
