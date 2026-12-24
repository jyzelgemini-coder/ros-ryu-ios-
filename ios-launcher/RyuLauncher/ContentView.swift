import SwiftUI

enum RyuTheme {
    static let bg = Color(red: 0.024, green: 0.027, blue: 0.039)
    static let card = Color(red: 0.071, green: 0.082, blue: 0.114)
    static let input = Color(red: 0.031, green: 0.035, blue: 0.051)
    static let red = Color(red: 0.882, green: 0.114, blue: 0.282)
    static let muted = Color(red: 0.60, green: 0.63, blue: 0.68)
    static let ok = Color(red: 0.227, green: 0.820, blue: 0.478)
    static let warn = Color(red: 0.961, green: 0.620, blue: 0.043)
}

struct ContentView: View {
    @EnvironmentObject var store: LauncherStore

    var body: some View {
        ZStack {
            RyuTheme.bg.ignoresSafeArea()
            if store.isLoading {
                SplashView()
            } else if store.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
    }
}

struct SplashView: View {
    var body: some View {
        VStack(spacing: 18) {
            Text("ROS RYU")
                .font(.system(size: 40, weight: .black))
                .foregroundStyle(.white)
            Text("LAUNCHER  •  iOS")
                .font(.caption.bold())
                .tracking(3)
                .foregroundStyle(RyuTheme.red)
            ProgressView()
                .tint(RyuTheme.red)
                .scaleEffect(1.2)
                .padding(.top, 8)
            Text("Connecting to rosryu.com...")
                .font(.footnote)
                .foregroundStyle(RyuTheme.muted)
        }
    }
}

struct LoginView: View {
    @EnvironmentObject var store: LauncherStore
    @State private var username = ""
    @State private var password = ""
    @State private var remember = true
    @State private var busy = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Spacer(minLength: 48)
                VStack(spacing: 6) {
                    Text("ROS RYU")
                        .font(.system(size: 38, weight: .black))
                        .foregroundStyle(.white)
                    Text("RYU LAUNCHER  •  v\(AppConfig.appVersion)")
                        .font(.caption.bold())
                        .tracking(2.5)
                        .foregroundStyle(RyuTheme.red)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("USERNAME")
                        .font(.caption2.bold())
                        .foregroundStyle(RyuTheme.muted)
                    TextField("Enter username", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(12)
                        .background(RyuTheme.input)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.14)))

                    Text("PASSWORD")
                        .font(.caption2.bold())
                        .foregroundStyle(RyuTheme.muted)
                    SecureField("Enter password", text: $password)
                        .padding(12)
                        .background(RyuTheme.input)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.14)))

                    Toggle("Remember session securely (Keychain)", isOn: $remember)
                        .font(.footnote)
                        .foregroundStyle(RyuTheme.muted)
                        .tint(RyuTheme.red)

                    if let err = store.errorMessage {
                        Text(err)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    Button {
                        Task {
                            busy = true
                            let pw = password
                            password = ""
                            _ = await store.login(username: username, password: pw, remember: remember)
                            busy = false
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if busy { ProgressView().tint(.white) }
                            else { Text("SIGN IN").font(.headline.bold()) }
                            Spacer()
                        }
                        .padding(.vertical, 13)
                        .background(RyuTheme.red)
                        .foregroundStyle(.white)
                        .cornerRadius(8)
                    }
                    .disabled(busy || username.isEmpty || password.isEmpty)
                }
                .padding(22)
                .background(RyuTheme.card)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(RyuTheme.red.opacity(0.45)))

                HStack(spacing: 24) {
                    if let reg = URL(string: AppConfig.registerURL) {
                        Link("Create Account", destination: reg).foregroundStyle(RyuTheme.muted)
                    }
                    if let disc = URL(string: AppConfig.discordURL) {
                        Link("Discord", destination: disc).foregroundStyle(RyuTheme.muted)
                    }
                }
                .font(.footnote.bold())
            }
            .padding(20)
        }
        .background(RyuTheme.bg)
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "flame.fill") }
            NewsView()
                .tabItem { Label("News", systemImage: "newspaper.fill") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(RyuTheme.red)
    }
}

struct HomeView: View {
    @EnvironmentObject var store: LauncherStore

    private var serverColor: Color {
        switch store.status?.server.status.lowercased() {
        case "online": return RyuTheme.ok
        case "maintenance", "degraded": return RyuTheme.warn
        default: return .red
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if store.status?.server.maintenanceMode == true {
                        Text("MAINTENANCE: \(store.status?.server.maintenanceMessage ?? "")")
                            .font(.footnote.bold())
                            .foregroundStyle(.yellow)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RyuTheme.warn.opacity(0.18))
                            .cornerRadius(8)
                    }

                    // Hero Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("ROS RYU")
                                .font(.largeTitle.black())
                                .foregroundStyle(.white)
                            Spacer()
                            HStack(spacing: 6) {
                                Circle().fill(serverColor).frame(width: 8, height: 8)
                                Text((store.status?.server.status ?? "offline").uppercased())
                                    .font(.caption.bold())
                                    .foregroundStyle(serverColor)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(RyuTheme.input)
                            .cornerRadius(20)
                        }

                        HStack(spacing: 12) {
                            StatBox(label: "ONLINE", value: "\(store.status?.server.onlinePlayers ?? 0)")
                            StatBox(label: "RANK", value: store.user?.rankTier ?? "Bronze")
                            StatBox(label: "DIAMONDS", value: "\(store.user?.diamonds ?? 0)")
                        }

                        if let portal = URL(string: AppConfig.portalURL) {
                            Link(destination: portal) {
                                HStack {
                                    Spacer()
                                    Text("OPEN CERTIFICATE & WEB PORTAL")
                                        .font(.subheadline.bold())
                                    Spacer()
                                }
                                .padding(.vertical, 12)
                                .background(RyuTheme.red)
                                .foregroundStyle(.white)
                                .cornerRadius(8)
                            }
                        }
                    }
                    .padding(18)
                    .background(RyuTheme.card)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(RyuTheme.red.opacity(0.45)))

                    Text("LATEST ANNOUNCEMENTS")
                        .font(.caption.bold())
                        .tracking(1.5)
                        .foregroundStyle(RyuTheme.muted)

                    if let items = store.status?.announcements, !items.isEmpty {
                        ForEach(items.prefix(4)) { item in
                            AnnouncementCard(item: item)
                        }
                    } else {
                        Text("No announcements right now.")
                            .font(.footnote)
                            .foregroundStyle(RyuTheme.muted)
                    }
                }
                .padding(16)
            }
            .background(RyuTheme.bg)
            .navigationTitle("RYU Launcher")
            .refreshable {
                await store.fetchStatus()
                await store.refreshProfile()
            }
        }
    }
}

struct StatBox: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption2.bold()).foregroundStyle(RyuTheme.muted)
            Text(value).font(.headline.bold()).foregroundStyle(.white).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RyuTheme.input)
        .cornerRadius(8)
    }
}

struct AnnouncementCard: View {
    let item: LauncherAnnouncement
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(item.category.uppercased())
                    .font(.caption2.bold())
                    .foregroundStyle(item.category == "maintenance" ? RyuTheme.warn : RyuTheme.red)
                Spacer()
                if let tag = item.versionTag, !tag.isEmpty {
                    Text(tag).font(.caption2.bold()).foregroundStyle(RyuTheme.muted)
                }
            }
            Text(item.title).font(.headline).foregroundStyle(.white)
            Text(item.body).font(.footnote).foregroundStyle(RyuTheme.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RyuTheme.card)
        .cornerRadius(10)
    }
}

struct NewsView: View {
    @EnvironmentObject var store: LauncherStore
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(store.status?.announcements ?? []) { item in
                        AnnouncementCard(item: item)
                    }
                    if (store.status?.announcements ?? []).isEmpty {
                        Text("No news or patch notes published yet.")
                            .foregroundStyle(RyuTheme.muted)
                            .padding(.top, 40)
                    }
                }
                .padding(16)
            }
            .background(RyuTheme.bg)
            .navigationTitle("News & Patches")
            .refreshable { await store.fetchStatus() }
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject var store: LauncherStore
    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    LabeledContent("Username", value: store.user?.username ?? "-")
                    LabeledContent("Game ID", value: store.user?.gameUid ?? "-")
                    LabeledContent("Rank Tier", value: "\(store.user?.rankTier ?? "Bronze") (\(store.user?.rankPoints ?? 1000) pts)")
                    LabeledContent("Diamonds", value: "\(store.user?.diamonds ?? 0)")
                }
                Section("Certificate Status") {
                    LabeledContent("Authorized", value: store.user?.certAuthorized == true ? "Yes" : "Revoked")
                    LabeledContent("Linked Cert", value: store.certValid ? "VALID" : "Missing / Inactive")
                    if let c = store.cert {
                        LabeledContent("Expires", value: c.notAfter)
                        Text("SHA-256: \(c.fingerprintSha256)").font(.caption2).foregroundStyle(RyuTheme.muted)
                    }
                    if let portal = URL(string: AppConfig.portalURL) {
                        Link("Upload / Manage Certificate on Web", destination: portal)
                            .foregroundStyle(RyuTheme.red)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(RyuTheme.bg)
            .navigationTitle("Profile & Cert")
            .refreshable { await store.refreshProfile() }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: LauncherStore
    var body: some View {
        NavigationStack {
            Form {
                Section("Server") {
                    TextField("Server URL", text: $store.serverURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section("Security") {
                    Toggle("Auto-login using iOS Keychain", isOn: $store.autoLogin)
                        .tint(RyuTheme.red)
                    Text("Passwords are never saved on this device.")
                        .font(.caption)
                        .foregroundStyle(RyuTheme.muted)
                }
                Section {
                    Button(role: .destructive) {
                        Task { await store.logout() }
                    } label: {
                        Text("Log Out / Switch Account")
                    }
                }
                Section("About") {
                    LabeledContent("Version", value: AppConfig.appVersion)
                    LabeledContent("Platform", value: "iOS 16.0+")
                }
            }
            .scrollContentBackground(.hidden)
            .background(RyuTheme.bg)
            .navigationTitle("Settings")
        }
    }
}
