package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class LearnerStartPolicyTest {
    @Test
    fun `overlay permission comes before runtime permissions and screen capture`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = false,
                runtimePermissionsRequested = false,
                missingRuntimePermissions = true,
            ),
        )

        assertEquals(LearnerStartStep.RequestOverlayPermission, step)
    }

    @Test
    fun `runtime permissions are requested before screen capture`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = true,
                runtimePermissionsRequested = false,
                missingRuntimePermissions = true,
            ),
        )

        assertEquals(LearnerStartStep.RequestRuntimePermissions, step)
    }

    @Test
    fun `screen capture is requested only after prerequisites were handled`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = true,
                runtimePermissionsRequested = true,
                missingRuntimePermissions = true,
            ),
        )

        assertEquals(LearnerStartStep.RequestScreenCapture, step)
    }

    @Test
    fun `granted runtime permissions go straight to screen capture`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = true,
                runtimePermissionsRequested = false,
                missingRuntimePermissions = false,
            ),
        )

        assertEquals(LearnerStartStep.RequestScreenCapture, step)
    }
}
