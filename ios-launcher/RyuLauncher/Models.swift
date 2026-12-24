import Foundation

struct AppConfig {
    static let defaultServerURL = "https://rosryu.com"
    static let appVersion = "1.0.0"
    static let registerURL = "https://rosryu.com/api/lregister"
    static let portalURL = "https://rosryu.com/api/login"
    static let discordURL = "https://discord.gg/rosryu"
}

struct ServerStatusResponse: Codable {
    let status: String
    let maintenanceMode: Bool
    let maintenanceMessage: String
    let statusNote: String
    let onlinePlayers: Int
    let requireCertForLauncher: Bool
    let requireCertForAppDownload: Bool?
    let latencyMs: Double?

    enum CodingKeys: String, CodingKey {
        case status
        case maintenanceMode = "maintenance_mode"
        case maintenanceMessage = "maintenance_message"
        case statusNote = "status_note"
        case onlinePlayers = "online_players"
        case requireCertForLauncher = "require_cert_for_launcher"
        case requireCertForAppDownload = "require_cert_for_app_download"
        case latencyMs = "latency_ms"
    }
}

struct LauncherAnnouncement: Codable, Identifiable {
    let id: Int
    let title: String
    let body: String
    let category: String
    let severity: String
    let versionTag: String?
    let createdAt: Int

    enum CodingKeys: String, CodingKey {
        case id, title, body, category, severity
        case versionTag = "version_tag"
        case createdAt = "created_at"
    }
}

struct LauncherGameSummary: Codable {
    let available: Bool
    let version: String?
    let totalSize: Int64
    let fileCount: Int
    let patchNotes: String?

    enum CodingKeys: String, CodingKey {
        case available, version
        case totalSize = "total_size"
        case fileCount = "file_count"
        case patchNotes = "patch_notes"
    }
}

struct StatusBundle: Codable {
    let server: ServerStatusResponse
    let game: LauncherGameSummary
    let announcements: [LauncherAnnouncement]
    let patchNotes: [LauncherAnnouncement]

    enum CodingKeys: String, CodingKey {
        case server, game, announcements
        case patchNotes = "patch_notes"
    }
}

struct UserProfile: Codable {
    let id: Int
    let gameUid: String
    let username: String
    let diamonds: Int
    let rankTier: String
    let rankPoints: Int
    let certAuthorized: Bool

    enum CodingKeys: String, CodingKey {
        case id, username, diamonds
        case gameUid = "game_uid"
        case rankTier = "rank_tier"
        case rankPoints = "rank_points"
        case certAuthorized = "cert_authorized"
    }
}

struct CertSummary: Codable {
    let fingerprintSha256: String
    let subject: String
    let issuer: String
    let notAfter: String
    let status: String

    enum CodingKeys: String, CodingKey {
        case subject, issuer, status
        case fingerprintSha256 = "fingerprint_sha256"
        case notAfter = "not_after"
    }
}

struct LoginResponse: Codable {
    let success: Bool
    let message: String?
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let certRequired: Bool?
    let certValid: Bool?
    let user: UserProfile?
    let certificate: CertSummary?

    enum CodingKeys: String, CodingKey {
        case success, message, user, certificate
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case certRequired = "cert_required"
        case certValid = "cert_valid"
    }
}

struct MeResponse: Codable {
    let success: Bool
    let user: UserProfile?
    let certRequired: Bool?
    let certValid: Bool?
    let certMessage: String?
    let certificate: CertSummary?

    enum CodingKeys: String, CodingKey {
        case success, user, certificate
        case certRequired = "cert_required"
        case certValid = "cert_valid"
        case certMessage = "cert_message"
    }
}
