import Foundation
import UIKit

@MainActor
final class LauncherStore: ObservableObject {
    @Published var isLoading = true
    @Published var isAuthenticated = false
    @Published var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: "ryu_server_url") }
    }
    @Published var autoLogin: Bool {
        didSet { UserDefaults.standard.set(autoLogin, forKey: "ryu_auto_login") }
    }
    @Published var status: StatusBundle?
    @Published var user: UserProfile?
    @Published var cert: CertSummary?
    @Published var certValid: Bool = false
    @Published var errorMessage: String?

    private var accessToken: String?
    private var refreshToken: String?

    private var deviceId: String {
        "ios-" + (UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString)
    }

    init() {
        self.serverURL = UserDefaults.standard.string(forKey: "ryu_server_url") ?? AppConfig.defaultServerURL
        if UserDefaults.standard.object(forKey: "ryu_auto_login") == nil {
            self.autoLogin = true
        } else {
            self.autoLogin = UserDefaults.standard.bool(forKey: "ryu_auto_login")
        }
    }

    private func endpoint(_ path: String) -> URL? {
        let base = serverURL.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return URL(string: base + path)
    }

    func startup() async {
        isLoading = true
        await fetchStatus()
        if autoLogin, let savedRefresh = KeychainStore.loadRefreshToken(), !savedRefresh.isEmpty {
            let ok = await refreshSession(savedRefresh)
            if ok {
                isAuthenticated = true
            } else {
                KeychainStore.clearRefreshToken()
            }
        }
        isLoading = false
    }

    func fetchStatus() async {
        guard let url = endpoint("/api/launcher/status") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            status = try JSONDecoder().decode(StatusBundle.self, from: data)
        } catch {
            // Keep existing status if transient failure
        }
    }

    func login(username: String, password: String, remember: Bool) async -> Bool {
        errorMessage = nil
        guard let url = endpoint("/api/launcher/auth/login") else {
            errorMessage = "Invalid server URL."
            return false
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: String] = [
            "username": username.trimmingCharacters(in: .whitespaces),
            "password": password,
            "device_id": deviceId,
            "os_version": "iOS " + UIDevice.current.systemVersion,
            "launcher_version": AppConfig.appVersion
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
            if decoded.success, let at = decoded.accessToken, let rt = decoded.refreshToken {
                self.accessToken = at
                self.refreshToken = rt
                self.user = decoded.user
                self.cert = decoded.certificate
                self.certValid = decoded.certValid ?? false
                if remember {
                    KeychainStore.saveRefreshToken(rt)
                } else {
                    KeychainStore.clearRefreshToken()
                }
                self.isAuthenticated = true
                await fetchStatus()
                return true
            }
            errorMessage = decoded.message ?? "Invalid username or password."
            return false
        } catch {
            errorMessage = "Could not connect to server. Check your internet connection."
            return false
        }
    }

    func refreshSession(_ token: String) async -> Bool {
        guard let url = endpoint("/api/launcher/auth/refresh") else { return false }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: [
            "refresh_token": token,
            "device_id": deviceId
        ])
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else { return false }
            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
            if decoded.success, let at = decoded.accessToken, let rt = decoded.refreshToken {
                self.accessToken = at
                self.refreshToken = rt
                self.user = decoded.user
                self.cert = decoded.certificate
                self.certValid = decoded.certValid ?? false
                KeychainStore.saveRefreshToken(rt)
                return true
            }
            return false
        } catch {
            return false
        }
    }

    func refreshProfile() async {
        guard let url = endpoint("/api/launcher/me"), let at = accessToken else { return }
        var req = URLRequest(url: url)
        req.setValue("Bearer \(at)", forHTTPHeaderField: "Authorization")
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, http.statusCode == 401, let rt = refreshToken {
                if await refreshSession(rt) {
                    await refreshProfile()
                }
                return
            }
            let decoded = try JSONDecoder().decode(MeResponse.self, from: data)
            if decoded.success {
                self.user = decoded.user
                self.cert = decoded.certificate
                self.certValid = decoded.certValid ?? false
            }
        } catch { }
    }

    func logout() async {
        if let url = endpoint("/api/launcher/auth/logout") {
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            if let at = accessToken {
                req.setValue("Bearer \(at)", forHTTPHeaderField: "Authorization")
            }
            req.httpBody = try? JSONSerialization.data(withJSONObject: ["refresh_token": refreshToken ?? ""])
            _ = try? await URLSession.shared.data(for: req)
        }
        accessToken = nil
        refreshToken = nil
        user = nil
        cert = nil
        certValid = false
        KeychainStore.clearRefreshToken()
        isAuthenticated = false
    }
}
