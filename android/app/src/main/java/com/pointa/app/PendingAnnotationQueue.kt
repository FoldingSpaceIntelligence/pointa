package com.pointa.app

class PendingAnnotationQueue(private val capacity: Int = 32) {
    private val payloads = ArrayDeque<String>()

    init {
        require(capacity > 0)
    }

    fun add(payload: String) {
        if (payloads.size == capacity) {
            payloads.removeFirst()
        }
        payloads.addLast(payload)
    }

    fun addAll(values: List<String>) {
        values.forEach(::add)
    }

    fun drain(): List<String> {
        val result = payloads.toList()
        payloads.clear()
        return result
    }

    val size: Int
        get() = payloads.size
}
