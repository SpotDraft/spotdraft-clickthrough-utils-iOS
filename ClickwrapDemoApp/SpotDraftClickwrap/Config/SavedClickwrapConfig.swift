import Foundation

struct SavedClickwrapConfig: Codable, Hashable, Identifiable {
    var id: String { clickwrapId }
    var name: String
    var clickwrapId: String
    var domain: String
    var baseURL: String
    var cluster: String

    private enum CodingKeys: String, CodingKey {
        case name, clickwrapId, domain, baseURL, cluster
    }
}
