import Foundation

enum IceConfigurationLoader {
    static func endpoint(for signalingURL: String) -> URL? {
        guard var components = URLComponents(string: signalingURL) else {
            return nil
        }
        switch components.scheme?.lowercased() {
        case "wss":
            components.scheme = "https"
        case "ws":
            components.scheme = "http"
        default:
            return nil
        }
        components.path = "/ice"
        components.query = nil
        components.fragment = nil
        return components.url
    }

    static func load(
        for signalingURL: String,
        session: URLSession = .shared
    ) async -> [WebRTCIceServer] {
        guard let endpoint = endpoint(for: signalingURL) else {
            return []
        }
        do {
            let (data, response) = try await session.data(from: endpoint)
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode) else {
                return []
            }
            return try parse(data)
        } catch {
            return []
        }
    }

    static func parse(_ data: Data) throws -> [WebRTCIceServer] {
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entries = object["iceServers"] as? [[String: Any]] else {
            return []
        }
        return entries.compactMap { entry in
            let urls: [String]
            if let array = entry["urls"] as? [String] {
                urls = array.filter { !$0.isEmpty }
            } else if let single = entry["urls"] as? String, !single.isEmpty {
                urls = [single]
            } else {
                return nil
            }
            guard !urls.isEmpty else {
                return nil
            }
            return WebRTCIceServer(
                urls: urls,
                username: entry["username"] as? String,
                credential: entry["credential"] as? String
            )
        }
    }
}
