import Foundation

enum ServerConfiguration {
    private static let key: [UInt8] = [
        0x50, 0x4f, 0x49, 0x4e, 0x54, 0x41, 0x2e, 0x57,
        0x53, 0x53, 0x2e, 0x56, 0x31, 0x2e, 0x32, 0x30,
    ]

    static var bundledURL: URL? {
        guard let encoded = Bundle.main.object(
            forInfoDictionaryKey: "PointaServerURLObfuscated"
        ) as? String else {
            return nil
        }
        return decode(encoded)
    }

    static func decode(_ encoded: String) -> URL? {
        let normalized = encoded.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty,
              let bytes = Data(base64Encoded: normalized) else {
            return nil
        }
        let decoded = Data(bytes.enumerated().map { index, value in
            value ^ key[index % key.count] ^ UInt8((index * 29) & 0xff)
        })
        guard let value = String(data: decoded, encoding: .utf8),
              let url = URL(string: value),
              url.scheme == "wss" else {
            return nil
        }
        return url
    }
}
