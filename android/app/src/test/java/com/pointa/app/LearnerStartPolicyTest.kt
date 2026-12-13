package com.pointa.app

import org.junit.Assert.assertEquals
import org.junit.Test

class LearnerStartPolicyTest {
    @Test
    fun `runtime permissions come before overlay and screen capture`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = false,
                runtimePermissionsRequested = false,
                missingRuntimePermissions = true,
            ),
        )

        assertEquals(LearnerStartStep.RequestRuntimePermissions, step)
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
    fun `denied runtime permissions stay blocked after the first request`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = true,
                runtimePermissionsRequested = true,
                missingRuntimePermissions = true,
            ),
        )

        assertEquals(LearnerStartStep.RequestRuntimePermissionSettings, step)
    }

    @Test
    fun `overlay permission is requested after runtime permissions are complete`() {
        val step = LearnerStartPolicy.next(
            LearnerPrerequisiteState(
                overlayGranted = false,
                runtimePermissionsRequested = false,
                missingRuntimePermissions = false,
            ),
        )

        assertEquals(LearnerStartStep.RequestOverlayPermission, step)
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
