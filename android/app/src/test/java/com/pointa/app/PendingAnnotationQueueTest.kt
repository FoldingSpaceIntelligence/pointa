package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class PendingAnnotationQueueTest {
    @Test
    fun `queue keeps newest annotations when capacity is reached`() {
        val queue = PendingAnnotationQueue(capacity = 2)

        queue.add("point-1")
        queue.add("point-2")
        queue.add("point-3")

        assertEquals(listOf("point-2", "point-3"), queue.drain())
        assertEquals(0, queue.size)
    }
}
