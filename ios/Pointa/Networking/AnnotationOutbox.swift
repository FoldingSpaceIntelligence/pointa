import Foundation

/// Holds annotation payloads until the data channel can accept them.
/// Capacity matches the Android teacher queue: the oldest mark is dropped first.
struct AnnotationOutbox {
    static let defaultCapacity = 32

    private var payloads: [Data] = []
    private let capacity: Int

    init(capacity: Int = AnnotationOutbox.defaultCapacity) {
        precondition(capacity > 0)
        self.capacity = capacity
    }

    var count: Int { payloads.count }

    mutating func submit(_ payload: Data, send: (Data) -> Bool) {
        if send(payload) {
            return
        }
        append(payload)
    }

    mutating func flush(send: (Data) -> Bool) {
        let pending = payloads
        payloads.removeAll()
        for (index, payload) in pending.enumerated() {
            if !send(payload) {
                for remaining in pending.dropFirst(index) {
                    append(remaining)
                }
                return
            }
        }
    }

    mutating func removeAll() {
        payloads.removeAll()
    }

    private mutating func append(_ payload: Data) {
        if payloads.count == capacity {
            payloads.removeFirst()
        }
        payloads.append(payload)
    }
}
