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
        guard !normalized.isEmpty else {
            return nil
        }
        let bytes: Data
        if let hex = decodeHex(normalized) {
            bytes = hex
        } else if let base64 = Data(base64Encoded: normalized) {
            bytes = base64
        } else {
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

    private static func decodeHex(_ value: String) -> Data? {
        guard value.count.isMultiple(of: 2),
              value.utf8.allSatisfy({
                  ($0 >= 48 && $0 <= 57) ||
                  ($0 >= 65 && $0 <= 70) ||
                  ($0 >= 97 && $0 <= 102)
              }) else {
            return nil
        }
        var bytes: [UInt8] = []
        bytes.reserveCapacity(value.count / 2)
        var index = value.startIndex
        while index < value.endIndex {
            let next = value.index(index, offsetBy: 2)
            guard let byte = UInt8(value[index..<next], radix: 16) else {
                return nil
            }
            bytes.append(byte)
            index = next
        }
        return Data(bytes)
    }
}
