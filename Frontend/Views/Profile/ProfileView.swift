import SwiftUI

/// Profile tab. Lets the user edit the fields the recommendation engine
/// reads and shows their name + user id status. Save sends a PATCH to public.profiles.
struct ProfileView: View {

    @EnvironmentObject var appState: AppState

    // Local edit copies. Initialized from currentUser, written back on Save.
    @State private var fullName: String = ""
    @State private var skillsInput: String = ""
    @State private var categoriesInput: String = ""
    @State private var locationPreference: String = "remote"

    @State private var educationLevel: String = "Bachelor"
    @State private var yearsExperience: Int = 0
    @State private var major: String = "Computer Science"

    @State private var saveStatus: String?

    private let educationOptions = ["Bachelor", "Master", "PhD"]
    private let experienceOptions = [0, 1, 2, 3, 4, 5]
    private let majorOptions = [
        "Computer Science",
        "Engineering",
        "Data Science",
        "Information Systems",
        "Mathematics",
        "Business",
        "Other"
    ]

    var body: some View {
        NavigationStack {
            Form {

                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 56, height: 56)
                            .foregroundColor(.blue)

                        VStack(alignment: .leading) {
                            Text(fullName.isEmpty ? "(no name)" : fullName)
                                .font(.headline)

                            if let id = appState.currentUser?.id {
                                Text(id.prefix(8) + "…")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                Section("Display name") {
                    TextField("Full name", text: $fullName)
                        .textInputAutocapitalization(.words)
                }

                Section(
                    header: Text("Skills"),
                    footer: Text("Comma-separated, e.g. Swift, Python, SQL, REST")
                ) {
                    TextField("Swift, Python, SQL, REST", text: $skillsInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section(
                    header: Text("Preferred categories"),
                    footer: Text("Comma-separated, e.g. Engineering, Data, Cybersecurity")
                ) {
                    TextField("Engineering, Data, Cybersecurity", text: $categoriesInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section(
                    header: Text("Location preference"),
                    footer: Text("Use \"remote\" or a city like \"New York, NY\".")
                ) {
                    TextField("remote", text: $locationPreference)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Education") {
                    Picker("Education level", selection: $educationLevel) {
                        ForEach(educationOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }

                    Picker("Years of experience", selection: $yearsExperience) {
                        ForEach(experienceOptions, id: \.self) { year in
                            if year == 5 {
                                Text("5+ years").tag(year)
                            } else {
                                Text("\(year) year\(year == 1 ? "" : "s")").tag(year)
                            }
                        }
                    }

                    Picker("Major", selection: $major) {
                        ForEach(majorOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                }

                if let status = saveStatus {
                    Section {
                        Text(status)
                            .font(.footnote)
                            .foregroundColor(.green)
                    }
                }

                if let err = appState.errorMessage, !err.isEmpty {
                    Section {
                        Text(err)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }

                Section {
                    Button {
                        Task { await save() }
                    } label: {
                        HStack {
                            if appState.isWorking { ProgressView() }

                            Text(appState.isWorking ? "Saving…" : "Save changes")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(appState.isWorking)
                }

                Section {
                    Button(role: .destructive) {
                        appState.logout()
                    } label: {
                        Text("Log out")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("Profile")
            .onAppear(perform: hydrateFromState)
            .onChange(of: appState.currentUser) { _ in
                hydrateFromState()
            }
        }
    }

    // MARK: - Helpers

    /// Pull values out of AppState into the local @State fields.
    private func hydrateFromState() {
        guard let user = appState.currentUser else { return }

        fullName = user.fullName
        skillsInput = user.skills.joined(separator: ", ")
        categoriesInput = user.preferredCategories.joined(separator: ", ")
        locationPreference = user.locationPreference

        educationLevel = user.educationLevel.isEmpty ? "Bachelor" : user.educationLevel
        yearsExperience = user.yearsExperience
        major = user.major.isEmpty ? "Computer Science" : user.major
    }

    /// Build the new profile and push it to Supabase via AppState.
    private func save() async {
        guard var profile = appState.currentUser else { return }

        profile.fullName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.skills = parseList(skillsInput)
        profile.preferredCategories = parseList(categoriesInput)
        profile.locationPreference = locationPreference.trimmingCharacters(in: .whitespacesAndNewlines)

        profile.educationLevel = educationLevel
        profile.yearsExperience = yearsExperience
        profile.major = major

        await appState.saveProfile(profile)

        if appState.errorMessage == nil {
            saveStatus = "Saved ✓"
        } else {
            saveStatus = nil
        }
    }

    /// Split a "a, b, c" string into ["a", "b", "c"] dropping blanks.
    private func parseList(_ raw: String) -> [String] {
        raw.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
