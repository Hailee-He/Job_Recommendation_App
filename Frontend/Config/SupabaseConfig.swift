import Foundation

/// Supabase project configuration.
///
/// IMPORTANT: Replace these placeholders with the values from your own
/// Supabase project (Project Settings -> API). The anon (publishable) key
/// is safe to ship in the iOS bundle because Row Level Security (RLS)
/// gates every row server-side.
///
/// For a real production app you would inject these via xcconfig or a
/// gitignored Secrets.plist. For a class project hard-coding them is fine.
enum SupabaseConfig {

    // ⚠️ REPLACE WITH YOUR SUPABASE PROJECT URL
    // Found in: Supabase Dashboard -> Project Settings -> API -> Project URL
    // Example: "https://abcdefghijkl.supabase.co"
    static let url: String = "YOUR_SUPABASE_PROJECT_URL"

    // ⚠️ REPLACE WITH YOUR SUPABASE ANON (PUBLISHABLE) KEY
    // Found in: Supabase Dashboard -> Project Settings -> API -> anon public key
    // Safe to ship in the iOS bundle - RLS still gates every row server-side.
    // Example: "sb_publishable_xxxxxxxxxxxxxxxxxxxxxx"
    static let anonKey: String = "YOUR_SUPABASE_ANON_KEY"

    // MARK: - Derived endpoints

    static var restURL: URL { URL(string: "\(url)/rest/v1")! }
    static var authURL: URL { URL(string: "\(url)/auth/v1")! }
}
