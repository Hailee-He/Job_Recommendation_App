import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

type SearchBody = {
  keyword?: string;
  location?: string;
  skills?: string[];
  limit?: number;
};

function safeText(value: unknown): string {
  return typeof value === "string" ? value : "";
}

function cleanText(value: string): string {
  return value
    .replace(/<[^>]*>/g, " ")
    .replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/\s+/g, " ")
    .trim();
}

function toBoolean(value: unknown): boolean {
  if (typeof value === "boolean") return value;

  if (typeof value === "string") {
    const normalized = value.trim().toLowerCase();
    return normalized === "true" || normalized === "yes" || normalized === "y";
  }

  return false;
}

/**
 * USAJOBS has structured fields for remote status.
 *
 * IMPORTANT:
 * Do NOT detect remote by searching words like "remote" or "telework"
 * in the description, because many postings contain text like:
 * "Telework eligible: No"
 *
 * Remote should only be true when RemoteIndicator is true.
 */
function detectRemoteFromUSAJOBS(descriptor: any, details: any): boolean {
  const remoteIndicator = toBoolean(descriptor?.RemoteIndicator);
  const detailRemoteIndicator = toBoolean(details?.RemoteIndicator);

  return remoteIndicator || detailRemoteIndicator;
}

const SKILL_KEYWORDS: Record<string, string[]> = {
  Swift: ["swift", "ios", "iphone", "xcode"],
  Python: ["python", "django", "flask", "pandas", "numpy"],
  SQL: ["sql", "database", "databases", "postgres", "postgresql", "mysql", "oracle"],
  Java: ["java", "spring", "spring boot"],
  JavaScript: ["javascript", "typescript", "node.js", "nodejs", "react", "vue", "angular"],

  REST: ["rest api", "restful", "api", "apis", "web service", "web services"],

  Engineering: [
    "engineering",
    "engineer",
    "engineering science",
    "engineering sciences",
    "technical experience",
  ],

  Electronics: [
    "electronics",
    "electronic",
    "electrical fields",
    "electrical systems",
    "electronic devices",
    "electronic equipment",
  ],

  "Computer Science": [
    "computer science",
    "software development",
    "software engineering",
    "programming",
    "computer systems",
    "computer specialist",
    "information technology",
  ],

  Mathematics: [
    "mathematics",
    "math",
    "calculus",
    "statistics",
    "statistical",
  ],

  "Data Analysis": [
    "data analysis",
    "analyzing data",
    "collecting and analyzing data",
    "trend analyses",
    "analytical",
  ],

  "Systems Engineering": [
    "systems",
    "system performance",
    "airspace systems",
    "nas systems",
    "system maintenance",
  ],

  Testing: [
    "testing",
    "test strategies",
    "test requirements",
    "operational test",
    "field maintenance",
    "test equipment",
    "troubleshooting",
  ],

  Communications: [
    "communications",
    "communication systems",
    "communications equipment",
    "telecommunications",
  ],

  Navigation: [
    "navigation",
    "navigational",
    "navigation systems",
  ],

  Radar: [
    "radar",
    "surveillance radar",
    "surface search radar",
  ],

  Cybersecurity: [
    "cybersecurity",
    "cyber",
    "security",
    "vulnerability",
    "threat",
    "risk",
  ],

  AWS: ["aws", "amazon web services", "cloud"],
  Azure: ["azure", "microsoft cloud"],
  Docker: ["docker", "container", "containers", "kubernetes"],
};

function extractSkills(text: string, userSkills: string[]): string[] {
  const lower = text.toLowerCase();
  const detected = new Set<string>();

  for (const [skill, keywords] of Object.entries(SKILL_KEYWORDS)) {
    if (keywords.some((keyword) => lower.includes(keyword))) {
      detected.add(skill);
    }
  }

  for (const skill of userSkills) {
    const cleanSkill = skill.trim();
    if (cleanSkill && lower.includes(cleanSkill.toLowerCase())) {
      detected.add(cleanSkill);
    }
  }

  return Array.from(detected);
}

function extractKeyRequirements(text: string): string[] {
  const lower = text.toLowerCase();
  const results = new Set<string>();

  if (
    lower.includes("degree: engineering") ||
    lower.includes("bachelor's degree in a school of engineering") ||
    lower.includes("bachelor’s degree in a school of engineering") ||
    lower.includes("engineering program")
  ) {
    results.add("Education: Engineering degree or related technical degree required");
  } else if (
    lower.includes("bachelor") ||
    lower.includes("degree") ||
    lower.includes("4-year course") ||
    lower.includes("four-year course")
  ) {
    results.add("Education: Bachelor's degree or related degree may be required");
  }

  if (
    lower.includes("master") ||
    lower.includes("master's") ||
    lower.includes("graduate-level") ||
    lower.includes("graduate education")
  ) {
    results.add("Education: Graduate-level education may be preferred or required");
  }

  if (
    lower.includes("ph.d") ||
    lower.includes("phd") ||
    lower.includes("doctoral") ||
    lower.includes("doctorate")
  ) {
    results.add("Education: Doctoral-level education may be accepted or required");
  }

  if (
    lower.includes("specialized experience") ||
    lower.includes("specialized work experience") ||
    lower.includes("1-year") ||
    lower.includes("1 year") ||
    lower.includes("one year") ||
    lower.includes("52 weeks")
  ) {
    results.add("Experience: At least 1 year of specialized experience may be required");
  }

  if (
    lower.includes("2 years") ||
    lower.includes("two years") ||
    lower.includes("2-year") ||
    lower.includes("progressively higher-level")
  ) {
    results.add("Experience: 2+ years or progressively higher-level experience may be required");
  }

  const majors: string[] = [];

  if (lower.includes("computer science")) majors.push("Computer Science");
  if (lower.includes("engineering") || lower.includes("engineer")) majors.push("Engineering");
  if (lower.includes("mathematics") || lower.includes("statistics")) majors.push("Mathematics");
  if (lower.includes("physics")) majors.push("Physics");
  if (lower.includes("chemistry")) majors.push("Chemistry");
  if (lower.includes("electronics") || lower.includes("electronic")) majors.push("Electronics");

  if (majors.length > 0) {
    results.add(`Major: ${Array.from(new Set(majors)).slice(0, 5).join(", ")} or related field`);
  }

  const focus: string[] = [];

  if (lower.includes("software development") || lower.includes("programming")) {
    focus.push("software development");
  }

  if (
    lower.includes("collecting and analyzing data") ||
    lower.includes("data analysis") ||
    lower.includes("trend analyses") ||
    lower.includes("analytical")
  ) {
    focus.push("data analysis");
  }

  if (lower.includes("communications") || lower.includes("telecommunications")) {
    focus.push("communications systems");
  }

  if (lower.includes("navigation") || lower.includes("navigational")) {
    focus.push("navigation systems");
  }

  if (lower.includes("radar")) {
    focus.push("radar systems");
  }

  if (lower.includes("testing") || lower.includes("test equipment") || lower.includes("troubleshooting")) {
    focus.push("testing / troubleshooting");
  }

  if (focus.length > 0) {
    results.add(`Focus: ${Array.from(new Set(focus)).slice(0, 4).join(", ")}`);
  }

  if (lower.includes("transcript") || lower.includes("transcripts")) {
    results.add("Documents: College transcript may be required");
  }

  return Array.from(results).slice(0, 6);
}

function normalizeApiKeyRequirements(value: unknown): string[] {
  if (!Array.isArray(value)) return [];

  return value
    .map((item) => {
      if (typeof item === "string") return cleanText(item);

      if (item && typeof item === "object") {
        const maybeObject = item as Record<string, unknown>;

        return cleanText(
          safeText(maybeObject.Name) ||
            safeText(maybeObject.Requirement) ||
            safeText(maybeObject.Description) ||
            safeText(maybeObject.Text)
        );
      }

      return "";
    })
    .filter((item) => item.length > 0);
}

function uniqueList(items: string[], limit = 6): string[] {
  const seen = new Set<string>();
  const result: string[] = [];

  for (const item of items) {
    const clean = cleanText(item);
    const key = clean.toLowerCase();

    if (!clean || seen.has(key)) continue;

    seen.add(key);
    result.push(clean);

    if (result.length >= limit) break;
  }

  return result;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body: SearchBody = await req.json().catch(() => ({}));

    const keyword = body.keyword?.trim() || "software engineer";
    const location = body.location?.trim() || "New York, NY";
    const userSkills = body.skills ?? [];
    const limit = Math.min(body.limit ?? 20, 50);

    const usajobsApiKey = Deno.env.get("USAJOBS_API_KEY");
    const usajobsUserAgent = Deno.env.get("USAJOBS_USER_AGENT");

    if (!usajobsApiKey || !usajobsUserAgent) {
      throw new Error("Missing USAJOBS_API_KEY or USAJOBS_USER_AGENT");
    }

    const url = new URL("https://data.usajobs.gov/api/search");
    url.searchParams.set("Keyword", keyword);
    url.searchParams.set("LocationName", location);
    url.searchParams.set("ResultsPerPage", String(limit));
    url.searchParams.set("Fields", "Full");
    url.searchParams.set("WhoMayApply", "Public");
    url.searchParams.set("SortField", "opendate");
    url.searchParams.set("SortDirection", "desc");

    const response = await fetch(url.toString(), {
      method: "GET",
      headers: {
        Host: "data.usajobs.gov",
        "User-Agent": usajobsUserAgent,
        "Authorization-Key": usajobsApiKey,
      },
    });

    if (!response.ok) {
      const raw = await response.text();
      throw new Error(`USAJOBS error ${response.status}: ${raw}`);
    }

    const rawData = await response.json();
    const items = rawData?.SearchResult?.SearchResultItems ?? [];

    const normalizedJobs = items
      .map((item: any) => {
        const d = item.MatchedObjectDescriptor ?? {};
        const details = d.UserArea?.Details ?? {};

        const positionId = safeText(d.PositionID);
        const title = cleanText(safeText(d.PositionTitle)) || "Untitled Position";
        const company = cleanText(safeText(d.OrganizationName)) || "U.S. Government";

        const locationDisplay =
          cleanText(safeText(d.PositionLocationDisplay)) ||
          (Array.isArray(d.PositionLocation)
            ? d.PositionLocation
                .map((x: any) => safeText(x.LocationName))
                .filter(Boolean)
                .join("; ")
            : "") ||
          location;

        const summary = cleanText(safeText(details.JobSummary));
        const qualification = cleanText(safeText(d.QualificationSummary));
        const majorDuties = cleanText(safeText(details.MajorDuties));
        const education = cleanText(safeText(details.Education));
        const requirementsText = cleanText(safeText(details.Requirements));
        const evaluations = cleanText(safeText(details.Evaluations));
        const otherInformation = cleanText(safeText(details.OtherInformation));

        const apiKeyRequirements = normalizeApiKeyRequirements(details.KeyRequirements);

        const jobCategoryNames = Array.isArray(d.JobCategory)
          ? d.JobCategory.map((x: any) => safeText(x.Name)).filter(Boolean)
          : [];

        const fullText = [
          title,
          company,
          summary,
          qualification,
          majorDuties,
          education,
          requirementsText,
          evaluations,
          otherInformation,
          apiKeyRequirements.join(" "),
          jobCategoryNames.join(" "),
          locationDisplay,
        ].join(" ");

        const extractedSkills = extractSkills(fullText, userSkills);

        const extractedKeyRequirements = extractKeyRequirements(fullText);
        const keyRequirements = uniqueList(
          [...apiKeyRequirements, ...extractedKeyRequirements],
          6
        );

        // Correct remote logic:
        // Only true when USAJOBS RemoteIndicator is true.
        // Do not mark remote just because text contains "telework".
        const isRemote = detectRemoteFromUSAJOBS(d, details);

        return {
          source: "USAJOBS",
          external_id: positionId,
          title,
          company,
          location: locationDisplay,
          category:
            extractedSkills.length > 0
              ? extractedSkills[0]
              : jobCategoryNames[0] || keyword,
          description:
            summary ||
            majorDuties ||
            qualification ||
            "No description provided.",
          requirements: [
            qualification,
            education,
            requirementsText,
            evaluations,
          ].filter((x) => x && x.length > 0),
          skills: extractedSkills,
          key_requirements: keyRequirements,
          is_remote: isRemote,
          posted_at: d.PublicationStartDate || new Date().toISOString(),
          job_url: d.PositionURI || "",
        };
      })
      .filter((job: any) => job.external_id);

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SERVICE_ROLE_KEY");

    if (!supabaseUrl || !serviceRoleKey) {
      throw new Error("Missing SUPABASE_URL or SERVICE_ROLE_KEY");
    }

    const supabaseAdmin = createClient(supabaseUrl, serviceRoleKey);

    const { data: savedJobs, error } = await supabaseAdmin
      .from("jobs")
      .upsert(normalizedJobs, {
        onConflict: "source,external_id",
      })
      .select("*");

    if (error) {
      throw new Error(JSON.stringify(error));
    }

    const rankedJobs = (savedJobs ?? []).sort((a: any, b: any) => {
      const aScore =
        (Array.isArray(a.skills) ? a.skills.length : 0) +
        (Array.isArray(a.key_requirements) ? a.key_requirements.length : 0) +
        (a.is_remote ? 1 : 0);

      const bScore =
        (Array.isArray(b.skills) ? b.skills.length : 0) +
        (Array.isArray(b.key_requirements) ? b.key_requirements.length : 0) +
        (b.is_remote ? 1 : 0);

      return bScore - aScore;
    });

    return new Response(JSON.stringify({ jobs: rankedJobs }), {
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json",
      },
    });
  } catch (error) {
    return new Response(
      JSON.stringify({
        error: error instanceof Error ? error.message : String(error),
      }),
      {
        status: 500,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      }
    );
  }
});